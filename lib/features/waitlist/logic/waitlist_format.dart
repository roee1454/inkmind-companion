import '../../calendar/logic/calendar_format.dart'
    show addDays, calWeekdayLetters, calWeekdays, dateOnly, hhmm, sameDay;
import '../../customers/logic/customer_format.dart' show phoneDisplay;
import '../data/waitlist_models.dart';

/// The days of a window, short: "יום ג׳", "ימי א׳, ג׳"; all seven read "כל יום".
String waitlistDays(List<int> days) {
  final sorted = ({...days}.where((d) => d >= 0 && d <= 6).toList()..sort());
  if (sorted.length == 7) return 'כל יום';
  final letters = sorted.map((d) => calWeekdayLetters[d]).join(', ');
  return '${sorted.length == 1 ? 'יום' : 'ימי'} $letters';
}

/// The hours an entry waits for: "11:00 עד 15:00" for a window, "14:00" for an exact slot. The word stands between the
/// two times because a dash between them is drawn the wrong way round in a right-to-left line.
String waitlistHours(WaitlistEntry e) {
  final w = e.window;
  if (w != null) return '${w.from} עד ${w.to}';
  final wanted = e.wantedStart;
  return wanted == null ? 'כל שעה' : hhmm(wanted.toLocal());
}

/// The day an entry waits for, in the device's time; null when it has no date.
DateTime? waitlistDay(WaitlistEntry e) {
  final wanted = e.wantedStart;
  return wanted == null ? null : dateOnly(wanted.toLocal());
}

/// "יום חמישי 24.12".
String waitlistDate(DateTime day) =>
    'יום ${calWeekdays[day.weekday % 7]} ${day.day}.${day.month}';

/// The heading of a day in the list; today and tomorrow are named.
String waitlistDayTitle(DateTime? day, DateTime now) {
  if (day == null) return 'בלי תאריך';
  final today = dateOnly(now);
  final lead = sameDay(day, today)
      ? 'היום · '
      : sameDay(day, addDays(today, 1))
      ? 'מחר · '
      : '';
  return '$lead${waitlistDate(day)}';
}

/// The artist in a row, where there is room for a first name; an entry that waits for anyone says so.
String waitlistArtistShort(WaitlistEntry e) {
  final name = e.artistName?.trim() ?? '';
  return name.isEmpty ? 'כל מקעקע' : name.split(RegExp(r'\s+')).first;
}

/// The one line under the name in the list: "11:00 עד 15:00 · יובל". The day is the heading above the row, so only an
/// entry with no date names its days here.
String waitlistLine(WaitlistEntry e) {
  final w = e.window;
  final when = e.wantedStart == null && w != null && w.days.isNotEmpty
      ? '${waitlistDays(w.days)} · ${waitlistHours(e)}'
      : waitlistHours(e);
  return '$when · ${waitlistArtistShort(e)}';
}

/// What the entry waits for, in full: "יום חמישי 24.12 · 14:00".
String waitlistWhen(WaitlistEntry e) {
  final day = waitlistDay(e);
  final w = e.window;
  if (day != null) return '${waitlistDate(day)} · ${waitlistHours(e)}';
  if (w != null && w.days.isNotEmpty) {
    return '${waitlistDays(w.days)} · ${waitlistHours(e)}';
  }
  return 'כל מועד פנוי';
}

/// "17.12": the day the person joined the list.
String waitlistSince(DateTime when) {
  final l = when.toLocal();
  return '${l.day}.${l.month}';
}

/// The entries that wait for one day ([day] null: with no date), first in line first.
class WaitlistDayGroup {
  const WaitlistDayGroup(this.day, this.entries);
  final DateTime? day;
  final List<WaitlistEntry> entries;
}

/// The list by the day waited for, nearest day first and the entries with no date last. Since an entry waits for one
/// date, each day is a line of its own: inside it the order is who joined first.
List<WaitlistDayGroup> waitlistByDay(List<WaitlistEntry> entries) {
  final byDay = <DateTime?, List<WaitlistEntry>>{};
  for (final e in entries) {
    (byDay[waitlistDay(e)] ??= []).add(e);
  }
  int inLine(WaitlistEntry a, WaitlistEntry b) =>
      a.joinedAt.compareTo(b.joinedAt);
  final days = byDay.keys.whereType<DateTime>().toList()..sort();
  return [
    for (final d in days) WaitlistDayGroup(d, byDay[d]!..sort(inLine)),
    if (byDay[null] != null) WaitlistDayGroup(null, byDay[null]!..sort(inLine)),
  ];
}

final _notDigit = RegExp(r'\D');

/// Whether [query] is found in what the entry shows: the customer's name, the artist, the piece, the date ("24.12",
/// "חמישי") or the phone. A phone is compared by its digits, so "0541112" finds "054-111-2233".
bool waitlistMatches(WaitlistEntry e, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final day = waitlistDay(e);
  final phone = e.customerPhone == null ? null : phoneDisplay(e.customerPhone!);
  final shown = [
    e.customerName,
    e.artistName,
    e.projectTitle,
    phone,
    if (day != null) waitlistDate(day),
  ].whereType<String>().join(' ').toLowerCase();
  if (shown.contains(q)) return true;
  // Only a query made of a phone's characters is read as one: "24.12" is a date, not the digits 2412.
  if (phone == null || !RegExp(r'^[\d\s+\-]+$').hasMatch(q)) return false;
  final digits = q.replaceAll(_notDigit, '');
  return digits.length >= 3 && phone.replaceAll(_notDigit, '').contains(digits);
}
