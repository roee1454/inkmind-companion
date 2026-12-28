import 'dart:convert';

import 'package:flutter/foundation.dart' show Uint8List, compute, kIsWeb;

import 'past_chat_models.dart';

/// The file the desktop program saves: every private WhatsApp chat of the studio's phone, as text. It is read on this
/// device, and only the chats staff choose leave it.
class PastChatsFile {
  const PastChatsFile({required this.chats, this.hiddenNumbers = 0});

  final List<FileChat> chats;

  /// Chats the program had to leave out because WhatsApp does not say whose number it is.
  final int hiddenNumbers;

  /// The oldest message of all.
  DateTime get since => chats.map((c) => c.messages.first.sentAt).reduce((a, b) => a.isBefore(b) ? a : b);
}

/// One chat of the file.
class FileChat {
  const FileChat({required this.phone, required this.name, this.profileName, required this.messages});

  final String phone;

  /// As the contact is saved in the phone; null when it is not.
  final String? name;

  /// The name they gave themselves in WhatsApp.
  final String? profileName;

  /// Oldest first, never empty.
  final List<FileMessage> messages;

  String get title => pastTitle(name: name, profileName: profileName, phone: phone);
}

/// A message as it stands in the file. [id] is WhatsApp's own, so the same one is never brought in twice.
class FileMessage extends PastMessage {
  const FileMessage({required super.id, required super.fromStudio, required super.kind, required super.body, required super.sentAt});

  Map<String, Object?> toJson() => {
    'key': id,
    'fromStudio': fromStudio,
    'kind': kind.name,
    'body': body.isEmpty ? null : body,
    'sentAt': sentAt.toIso8601String(),
  };
}

/// Why a file cannot be used, in words for whoever picked it.
class PastChatsFileError implements Exception {
  const PastChatsFileError(this.message);
  final String message;

  static const wrongFile = PastChatsFileError('זה לא קובץ השיחות. בחרו את הקובץ שהתוכנה במחשב שמרה.');
  static const newer = PastChatsFileError('הקובץ נשמר בגרסה חדשה יותר של התוכנה. עדכנו את האפליקציה ונסו שוב.');
  static const empty = PastChatsFileError('אין שיחות בקובץ הזה.');
}

/// The newest version of the file this app reads.
const pastChatsFileVersion = 1;

/// Reads the file. A file of years is tens of megabytes, so where there are threads it is read on another one.
Future<PastChatsFile> readPastChatsFile(Uint8List bytes) async {
  // A browser has none, and stands still meanwhile: first let it draw that the file is being read.
  if (kIsWeb) await Future<void>.delayed(const Duration(milliseconds: 60));
  final (file, error) = await compute(_read, bytes);
  return file ?? (throw error!);
}

(PastChatsFile?, PastChatsFileError?) _read(Uint8List bytes) {
  try {
    return (parsePastChatsFile(utf8.decode(bytes)), null);
  } on PastChatsFileError catch (e) {
    return (null, e);
  } on Object {
    return (null, PastChatsFileError.wrongFile);
  }
}

final _phone = RegExp(r'^\+[1-9]\d{6,14}$');

/// The words of the file. Throws a [PastChatsFileError], or anything at all for something that is not the file.
PastChatsFile parsePastChatsFile(String text) {
  final json = jsonDecode(text);
  if (json is! Map || json['format'] != 'past-chats') throw PastChatsFileError.wrongFile;
  if ((json['version'] as num) > pastChatsFileVersion) throw PastChatsFileError.newer;
  final chats = <FileChat>[];
  for (final c in (json['chats'] as List).cast<Map<String, dynamic>>()) {
    final phone = c['phone'] as String;
    final messages = [for (final m in (c['messages'] as List).cast<Map<String, dynamic>>()) _message(m)]..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    // The server takes no other number, and would refuse the chats sent along with it.
    if (messages.isEmpty || !_phone.hasMatch(phone)) continue;
    chats.add(FileChat(phone: phone, name: _name(c['name']), profileName: _name(c['profileName']), messages: messages));
  }
  if (chats.isEmpty) throw PastChatsFileError.empty;
  chats.sort((a, b) => b.messages.last.sentAt.compareTo(a.messages.last.sentAt));
  return PastChatsFile(chats: chats, hiddenNumbers: ((json['skipped'] as Map?)?['noNumber'] as num?)?.toInt() ?? 0);
}

/// The server takes names of up to 200 letters; an emoji counts for more than one.
String? _name(Object? wire) => switch ((wire as String?)?.trim()) {
  null || '' => null,
  final name => name.runes.length > 100 ? '${String.fromCharCodes(name.runes.take(100))}…' : name,
};

FileMessage _message(Map<String, dynamic> m) => FileMessage(
  id: m['key'] as String,
  fromStudio: m['fromStudio'] as bool,
  kind: PastKind.of(m['kind'] as String),
  body: (m['body'] as String?)?.trim() ?? '',
  sentAt: DateTime.parse(m['sentAt'] as String).toUtc(),
);
