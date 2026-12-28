import '../../../ui/ui.dart' show hebrewMonths;
import '../data/past_chats_file.dart';

/// How far back to bring chats: messages from the first day of a month on.
class ImportRange {
  const ImportRange({required this.label, required this.from, required this.chats});

  final String label;

  /// Null brings everything.
  final DateTime? from;

  /// How many chats of the file have a message in it.
  final int chats;
}

/// The ranges worth offering for [file]: the last months that are shorter than what is in it, then all of it.
List<ImportRange> rangesOf(PastChatsFile file, DateTime now) {
  final since = file.since.toLocal();
  return [
    for (final (label, months) in const [('3 החודשים האחרונים', 3), ('חצי השנה האחרונה', 6), ('השנה האחרונה', 12)])
      if (DateTime(now.year, now.month - months) case final from when from.isAfter(since))
        ImportRange(label: label, from: from, chats: _count(file, from)),
    ImportRange(label: 'כל מה שבקובץ', from: null, chats: file.chats.length),
  ];
}

/// The range that is chosen before anyone chose: half a year, or the nearest there is.
ImportRange usualRange(List<ImportRange> ranges) =>
    ranges.where((r) => r.from != null).take(2).lastOrNull ?? ranges.last;

ImportRange rangeFrom(PastChatsFile file, DateTime month) => ImportRange(label: 'חודש אחר', from: month, chats: _count(file, month));

int _count(PastChatsFile file, DateTime from) => file.chats.where((c) => !c.messages.last.sentAt.isBefore(from)).length;

/// "מיולי 2026".
String sinceMonth(DateTime month) => 'מ${hebrewMonths[month.month - 1]} ${month.year}';

/// A chat staff can choose to bring: what is left of it in the range.
class ImportCandidate {
  const ImportCandidate({required this.chat, required this.likely});

  final FileChat chat;

  /// Reads like a conversation with a customer.
  final bool likely;
}

/// The chats of [file] that have something since [from], cut to it, the newest first.
List<ImportCandidate> candidatesOf(PastChatsFile file, DateTime? from) => [
  for (final chat in file.chats)
    if (from == null || !chat.messages.last.sentAt.isBefore(from))
      ImportCandidate(
        chat: from == null || !chat.messages.first.sentAt.isBefore(from)
            ? chat
            : FileChat(
                phone: chat.phone,
                name: chat.name,
                profileName: chat.profileName,
                messages: [for (final m in chat.messages) if (!m.sentAt.isBefore(from)) m],
              ),
        likely: readsLikeCustomer(chat),
      ),
];

/// One of these is enough: hardly anyone else writes them to a tattoo studio.
final _surely = RegExp('קעקוע|קיעקוע|טאטו|סקיצ|מקדמה|קאבר|פירסינג|tattoo|cover.?up|piercing', caseSensitive: false);

/// Words of any appointment. A doctor's or a friend's has one of them, so from a saved contact it takes two different ones.
final _maybe = [
  RegExp('(?<![א-ת])[ולבהמש]{0,2}תור(ים)?(?![א-ת])'),
  RegExp('מחיר|כמה (זה )?(עולה|יעלה|יוצא)'),
  RegExp('לקבוע|פגישת ייעוץ|(?<![א-ת])ייעוץ'),
  RegExp('סטודיו|studio', caseSensitive: false),
  RegExp('(?<![א-ת])(ביט|פייבוקס)(?![א-ת])'),
  RegExp('כתובת|איפה אתם'),
  RegExp('פרטים|זמינות'),
];

/// Whether [chat] reads like one with a customer: by how the contact was saved, or by what was written.
bool readsLikeCustomer(FileChat chat) {
  if (_surely.hasMatch('${chat.name} ${chat.profileName}')) return true;
  // Whoever writes to the studio's number and was never saved is hardly family.
  final enough = chat.name == null ? 1 : 2;
  final seen = <int>{};
  for (final m in chat.messages) {
    if (m.body.isEmpty) continue;
    if (_surely.hasMatch(m.body)) return true;
    for (final (i, words) in _maybe.indexed) {
      if (!seen.contains(i) && words.hasMatch(m.body)) seen.add(i);
    }
    if (seen.length >= enough) return true;
  }
  return false;
}
