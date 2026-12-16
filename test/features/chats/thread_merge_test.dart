import 'package:flutter_test/flutter_test.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/logic/thread_merge.dart';
import 'package:companion/ui/app_messaging.dart' show MessageSender;

ChatMessage msg(
  String id,
  int minute, {
  MessageSender sender = MessageSender.client,
  String body = 'x',
  DeliveryStatus? status,
  String? clientId,
}) => ChatMessage(
  id: id,
  sender: sender,
  body: body,
  timestamp: DateTime.utc(2026, 12, 16, 10, minute),
  status: status,
  clientId: clientId,
);

void main() {
  group('mergeThreadPage', () {
    test('keeps the older pages and takes the new tail', () {
      final merged = mergeThreadPage(
        [msg('a', 1), msg('b', 2), msg('c', 3)],
        [msg('b', 2), msg('c', 3), msg('d', 4)],
      );
      expect(merged.map((m) => m.id), ['a', 'b', 'c', 'd']);
    });

    test('a reload that answers with older data does not drop a message that landed meanwhile', () {
      final merged = mergeThreadPage(
        [msg('b', 2), msg('c', 3), msg('d', 4)],
        [msg('b', 2), msg('c', 3)],
      );
      expect(merged.map((m) => m.id), ['b', 'c', 'd']);
    });

    test('a failed send stays, with its try-again, after a reload', () {
      final failed = msg(
        'local-1',
        5,
        sender: MessageSender.staff,
        body: 'hi',
        status: DeliveryStatus.failed,
      );
      final merged = mergeThreadPage(
        [msg('c', 3), failed],
        [msg('c', 3), msg('d', 6)],
      );
      expect(merged.map((m) => m.id), ['c', 'd', 'local-1']);
    });

    test('a send on its way stays until the page holds it, then is not shown twice', () {
      final sending = msg(
        'local-1',
        5,
        sender: MessageSender.staff,
        body: 'hi',
        status: DeliveryStatus.sending,
      );
      expect(
        mergeThreadPage([msg('c', 3), sending], [msg('c', 3)]).map((m) => m.id),
        ['c', 'local-1'],
      );
      final arrived = msg(
        'srv-9',
        5,
        sender: MessageSender.staff,
        body: 'hi',
        status: DeliveryStatus.sent,
      );
      expect(
        mergeThreadPage(
          [msg('c', 3), sending],
          [msg('c', 3), arrived],
        ).map((m) => m.id),
        ['c', 'srv-9'],
      );
    });
  });

  group('replaceLocal', () {
    test("swaps the local message for the server's copy", () {
      final out = replaceLocal(
        [msg('c', 3), msg('local-1', 5)],
        'local-1',
        msg('srv-9', 5),
      );
      expect(out.map((m) => m.id), ['c', 'srv-9']);
    });

    test('drops the local message when a reload already brought the copy', () {
      final out = replaceLocal(
        [msg('srv-9', 5), msg('local-1', 5)],
        'local-1',
        msg('srv-9', 5),
      );
      expect(out.map((m) => m.id), ['srv-9']);
    });

    test('a send that failed stays, marked failed, in its place', () {
      final out = replaceLocal(
        [msg('c', 3), msg('local-1', 5, status: DeliveryStatus.sending)],
        'local-1',
        msg('local-1', 5, status: DeliveryStatus.failed),
      );
      expect(out.map((m) => m.id), ['c', 'local-1']);
      expect(out.last.status, DeliveryStatus.failed);
    });
  });

  group('upsertMessage', () {
    test('a new message goes in by time, before the sends still on their way', () {
      final sending = msg('local-1', 5, sender: MessageSender.staff, body: 'hi', status: DeliveryStatus.sending);
      final out = upsertMessage([msg('a', 1), msg('c', 3), sending], msg('b', 2));
      expect(out.map((m) => m.id), ['a', 'b', 'c', 'local-1']);
    });

    test('a delivery tick replaces the message in place', () {
      final out = upsertMessage(
        [msg('a', 1), msg('b', 2, status: DeliveryStatus.sent)],
        msg('b', 2, status: DeliveryStatus.read),
      );
      expect(out.map((m) => (m.id, m.status)), [('a', null), ('b', DeliveryStatus.read)]);
    });

    test("the server's copy of a send replaces the clock", () {
      final sending = msg('local-1', 5, sender: MessageSender.staff, body: 'hi', status: DeliveryStatus.sending);
      final out = upsertMessage([msg('a', 1), sending], msg('s1', 5, sender: MessageSender.staff, body: 'hi'));
      expect(out.map((m) => m.id), ['a', 's1']);
    });
  });

  group('client ids', () {
    test("the server's copy replaces the send with the same client id, even when an identical line was sent twice", () {
      final first = msg('local-a', 5, sender: MessageSender.staff, body: 'hi', status: DeliveryStatus.sending, clientId: 'a');
      final second = msg('local-b', 5, sender: MessageSender.staff, body: 'hi', status: DeliveryStatus.sending, clientId: 'b');
      final out = upsertMessage([first, second], msg('s2', 5, sender: MessageSender.staff, body: 'hi', clientId: 'b'));
      expect(out.map((m) => m.id), ['local-a', 's2']);
    });

    test('a send marked failed whose copy arrives after all is replaced, not shown twice', () {
      final failed = msg('local-a', 5, sender: MessageSender.staff, body: 'hi', status: DeliveryStatus.failed, clientId: 'a');
      expect(mergeThreadPage([failed], [msg('s1', 5, sender: MessageSender.staff, body: 'hi', clientId: 'a')]).map((m) => m.id), ['s1']);
      expect(upsertMessage([failed], msg('s1', 5, sender: MessageSender.staff, body: 'hi', clientId: 'a')).map((m) => m.id), ['s1']);
    });
  });
}
