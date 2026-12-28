import 'dart:math' as math;

import 'past_chats_file.dart';

/// Chats that go to the server in one call.
class ImportBatch {
  ImportBatch._(this.chats, this.size, this.finished);

  /// As the server reads them.
  final List<Map<String, Object?>> chats;

  /// About how many bytes it is.
  final int size;

  /// How many chats are whole on the server after this call; a long chat goes in several.
  final int finished;
}

/// What the server takes in one call, with room to spare: it reads up to 5 MB, 200 chats, 2,000 messages of a chat. Small
/// calls also show progress, and lose little when the connection drops.
const _maxBytes = 1500000, _maxChats = 40, _maxMessages = 1000;

/// Cuts [chats] into calls.
List<ImportBatch> importBatches(Iterable<FileChat> chats) {
  final out = <ImportBatch>[];
  var open = <Map<String, Object?>>[], size = 0, finished = 0;
  void close() {
    if (open.isEmpty) return;
    out.add(ImportBatch._(open, size, finished));
    open = [];
    size = finished = 0;
  }

  for (final chat in chats) {
    for (var i = 0; i < chat.messages.length; ) {
      final part = <Map<String, Object?>>[];
      var bytes = 100;
      final end = math.min(i + _maxMessages, chat.messages.length);
      while (i < end && (part.isEmpty || bytes < _maxBytes)) {
        final m = chat.messages[i++];
        part.add(m.toJson());
        // Hebrew takes two bytes a letter; the rest of a message is about 150.
        bytes += m.body.length * 2 + 150;
      }
      if (size + bytes > _maxBytes || open.length == _maxChats) close();
      open.add({'phone': chat.phone, 'name': chat.name, 'profileName': chat.profileName, 'messages': part});
      size += bytes;
      if (i == chat.messages.length) finished++;
    }
  }
  close();
  return out;
}
