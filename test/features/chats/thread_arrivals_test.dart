import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/logic/thread_arrivals.dart';
import 'package:companion/ui/app_messaging.dart' show MessageSender;
import 'package:flutter_test/flutter_test.dart';

ChatMessage msg(String id, {String? clientId}) =>
    ChatMessage(id: id, sender: MessageSender.client, body: id, timestamp: DateTime.utc(2026, 12, 28, 10), clientId: clientId);

void main() {
  List<String> arrived(List<ChatMessage> before, List<ChatMessage> now) => [for (final m in arrivalsIn(before, now)) m.id];

  test('what came after the messages that were there, in order', () {
    expect(arrived([msg('a'), msg('b')], [msg('a'), msg('b'), msg('c'), msg('d')]), ['c', 'd']);
  });

  test('older messages that were loaded did not just arrive', () {
    expect(arrived([msg('c')], [msg('a'), msg('b'), msg('c')]), isEmpty);
  });

  test("the server's copy of a send is the same message", () {
    final local = msg('${ChatMessage.localIdPrefix}k1', clientId: 'k1'), copy = msg('m9', clientId: 'k1');
    expect(local.key, copy.key);
    expect(arrived([msg('a')], [msg('a'), local]), [local.id]);
    expect(arrived([msg('a'), local], [msg('a'), copy]), isEmpty);
  });

  test('a message that comes while a send is on its way stands before it', () {
    final local = msg('${ChatMessage.localIdPrefix}k1', clientId: 'k1');
    expect(arrived([msg('a'), local], [msg('a'), msg('b'), local]), ['b']);
  });

  test('a long silence brings many at once, and then none of them moves', () {
    expect(arrived([msg('a')], [msg('a'), for (var i = 0; i < 7; i++) msg('n$i')]), isEmpty);
  });
}
