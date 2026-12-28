import '../../../ui/ui.dart' show formatAmount;
import '../../chats/logic/chat_format.dart' show inboxTime;
import '../data/past_chat_models.dart';

/// 1 -> "שיחה אחת", 96 -> "96 שיחות".
String chatsCount(int n) => n == 1 ? 'שיחה אחת' : '${formatAmount(n)} שיחות';

/// A row's time: as in the inbox, with the year when it is another one. Old chats go years back.
String pastTime(DateTime at, DateTime now) {
  final local = at.toLocal();
  return local.year == now.year || now.difference(local).inDays < 7 ? inboxTime(at, now) : '${local.day}.${local.month}.${local.year % 100}';
}

/// The last message in a row: "את/ה: " before what the studio wrote, as in the inbox.
String lastLine(PastMessage m) => m.fromStudio ? 'את/ה: ${m.line}' : m.line;

/// 1 -> "הודעה אחת", 96 -> "96 הודעות".
String messagesCount(int n) => n == 1 ? 'הודעה אחת' : '${formatAmount(n)} הודעות';
