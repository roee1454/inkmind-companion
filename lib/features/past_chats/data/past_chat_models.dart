import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show phoneDisplay;

/// What a message of the past was. Only its words were brought in: a picture or a recording is a line that says so.
enum PastKind {
  text('הודעה', null),
  image('תמונה', AppIcons.image),
  video('סרטון', AppIcons.play),
  audio('הודעה קולית', AppIcons.mic),
  document('קובץ', AppIcons.fileText),
  sticker('מדבקה', AppIcons.smile),
  location('מיקום', AppIcons.home),
  contact('איש קשר', AppIcons.contacts),
  other('הודעה שלא ניתן להציג', AppIcons.helpCircle);

  const PastKind(this.label, this.icon);
  final String label;
  final AppGlyph? icon;

  /// The names are the wire's own. One this version does not know is shown as [other].
  static PastKind of(String wire) => values.where((k) => k.name == wire).firstOrNull ?? other;
}

/// One message of a past chat.
class PastMessage {
  const PastMessage({required this.id, required this.fromStudio, required this.kind, required this.body, required this.sentAt});

  final String id;
  final bool fromStudio;
  final PastKind kind;

  /// The words, or a picture's caption; empty when there are none.
  final String body;
  final DateTime sentAt;

  /// In one line: the words, or what it was.
  String get line => body.isEmpty ? kind.label : body.replaceAll(RegExp(r'\s*\n\s*'), ' ');
}

/// What to call whoever is in a chat of the phone: as they were saved in it, or the way WhatsApp writes someone who was
/// not, by the name they gave themselves after a "~". Their number when neither is known.
String pastTitle({required String? name, required String? profileName, required String phone}) =>
    name ?? (profileName == null ? _phone(phone) : '~$profileName');

/// A number from abroad keeps its plus in front, also between Hebrew words.
String _phone(String phone) => switch (phoneDisplay(phone)) {
  final p when p.startsWith('+') => '\u200E$p',
  final p => p,
};

/// A WhatsApp chat from before the studio worked here, as the history archive lists it.
class PastChat {
  const PastChat({
    required this.id,
    required this.name,
    this.profileName,
    required this.phone,
    required this.conversationId,
    required this.messageCount,
    required this.last,
  });

  final String id;

  /// As the contact was saved in the phone; null when it was not.
  final String? name;

  /// The name they gave themselves in WhatsApp.
  final String? profileName;
  final String phone;

  /// The conversation it became, once the customer or the studio wrote again; null while it is only history.
  final String? conversationId;
  final int messageCount;

  /// The newest message, its words cut to a preview.
  final PastMessage last;

  String get title => pastTitle(name: name, profileName: profileName, phone: phone);

  /// What to call them once they are a customer: the "~" is only for a list.
  String? get anyName => name ?? profileName;
}

/// A page of the history archive, the newest chat first.
class PastChatsPage {
  const PastChatsPage({required this.chats, required this.total, required this.nextCursor});
  final List<PastChat> chats;

  /// How many there are in all, with the same search.
  final int total;
  final String? nextCursor;
}

/// Part of a past chat, oldest first.
class PastMessagesPage {
  const PastMessagesPage({required this.messages, required this.hasMore});
  final List<PastMessage> messages;
  final bool hasMore;
}
