import 'package:flutter_test/flutter_test.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/logic/album_groups.dart';
import 'package:companion/ui/app_messaging.dart' show MessageSender;

ChatMessage pic(
  String id,
  int second, {
  MessageSender sender = MessageSender.client,
  bool withMedia = true,
  String type = 'image',
}) => ChatMessage(
  id: id,
  sender: sender,
  body: '',
  type: type,
  timestamp: DateTime.utc(2026, 12, 19, 10, 0, second),
  media: withMedia ? MessageMedia(url: 'https://x/$id') : null,
);

List<List<String>> ids(List<ThreadItem> items) => [
  for (final i in items) [for (final m in i.messages) m.id],
];

void main() {
  test('pictures sent seconds apart by the customer form one album', () {
    expect(ids(groupAlbums([pic('a', 0), pic('b', 2), pic('c', 4)])), [
      ['a', 'b', 'c'],
    ]);
  });

  test('a long pause starts a new picture', () {
    expect(ids(groupAlbums([pic('a', 0), pic('b', 40)])), [
      ['a'],
      ['b'],
    ]);
  });

  test('a text in between, or another sender, breaks the album', () {
    expect(
      ids(groupAlbums([pic('a', 0), pic('t', 1, type: 'text', withMedia: false), pic('b', 2)])),
      [
        ['a'],
        ['t'],
        ['b'],
      ],
    );
    expect(ids(groupAlbums([pic('a', 0), pic('b', 1, sender: MessageSender.staff)])), [
      ['a'],
      ['b'],
    ]);
  });

  test('an album holds at most ten pictures', () {
    final items = groupAlbums([for (var i = 0; i < 12; i++) pic('p$i', i)]);
    expect(items.map((i) => i.messages.length), [10, 2]);
  });

  test('a picture whose file is not ready is never folded in', () {
    expect(ids(groupAlbums([pic('a', 0), pic('b', 1, withMedia: false)])), [
      ['a'],
      ['b'],
    ]);
  });
}
