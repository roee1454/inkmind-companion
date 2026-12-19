import '../../../ui/app_messaging.dart' show MessageSender;
import '../data/chat_models.dart';

/// One thing the thread draws: a single message, or the pictures of one WhatsApp album.
class ThreadItem {
  const ThreadItem(this.messages);

  /// One message, or two or more pictures sent together.
  final List<ChatMessage> messages;

  bool get isAlbum => messages.length > 1;
  ChatMessage get first => messages.first;
  ChatMessage get last => messages.last;
}

/// WhatsApp shows pictures sent together as one album, but its Cloud API delivers each as a separate image message
/// with no album id. An album is recognised the way the phone sees it: pictures from the same customer, one after the
/// other with nothing in between, seconds apart.
const albumMaxGap = Duration(seconds: 15);

/// WhatsApp puts at most this many pictures in an album.
const albumMaxPictures = 10;

bool _albumPicture(ChatMessage m) => m.isImage && m.media != null && !m.local && !m.failed;

bool _sameAlbum(ChatMessage prev, ChatMessage next, int count) =>
    count < albumMaxPictures &&
    _albumPicture(prev) &&
    _albumPicture(next) &&
    prev.sender == MessageSender.client &&
    next.sender == MessageSender.client &&
    next.timestamp.difference(prev.timestamp).abs() <= albumMaxGap;

/// Folds consecutive pictures of one album into one [ThreadItem]; everything else stays a one-message item.
List<ThreadItem> groupAlbums(List<ChatMessage> messages) {
  final items = <List<ChatMessage>>[];
  for (final m in messages) {
    final current = items.lastOrNull;
    if (current != null && _sameAlbum(current.last, m, current.length)) {
      current.add(m);
    } else {
      items.add([m]);
    }
  }
  return [for (final i in items) ThreadItem(i)];
}
