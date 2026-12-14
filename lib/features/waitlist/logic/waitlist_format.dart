import '../../bot_cards/logic/bot_card_format.dart' show botSlotLabel;
import '../../calendar/logic/calendar_format.dart' show calWeekdays;
import '../data/waitlist_models.dart';

/// "ימים א׳, ג׳" style names are spelled out: "ראשון, שלישי"; all seven days read "כל יום".
String waitlistDays(List<int> days) {
  final sorted = ({...days}.where((d) => d >= 0 && d <= 6).toList()..sort());
  if (sorted.length == 7) return 'כל יום';
  return sorted.map((d) => calWeekdays[d]).join(', ');
}

/// What the person waits for, in one line.
String waitlistWants(WaitlistEntry e) {
  final wanted = e.wantedStart;
  final current = e.currentAppointmentStart;
  if (wanted != null && current != null) {
    return 'מעדיף/ה את ${botSlotLabel(wanted)}, יש תור ב־${botSlotLabel(current)}';
  }
  if (wanted != null) return 'מחכה למועד ${botSlotLabel(wanted)}';
  final w = e.window;
  if (w != null && w.days.isNotEmpty)
    return '${waitlistDays(w.days)} · ${w.from}–${w.to}';
  return 'כל מועד פנוי';
}

/// "12.12 · 09:30".
String waitlistJoined(DateTime when) {
  final l = when.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${l.day}.${l.month} · ${two(l.hour)}:${two(l.minute)}';
}
