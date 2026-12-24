import '../../../ui/ui.dart' show formatAmount;

/// Keeps a numeric range ("09:30 - 10:00") in reading order inside right-to-left text: an en dash would otherwise
/// flip the two numbers. Wraps it in a left-to-right isolate (LRI ... PDI).
String ltrRange(String s) => '\u2066$s\u2069';

const calMonths = ['ינואר', 'פברואר', 'מרץ', 'אפריל', 'מאי', 'יוני', 'יולי', 'אוגוסט', 'ספטמבר', 'אוקטובר', 'נובמבר', 'דצמבר'];

/// Israeli week: Sunday first. Index = `DateTime.weekday % 7`.
const calWeekdays = ['ראשון', 'שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת'];
const calWeekdayLetters = ['א׳', 'ב׳', 'ג׳', 'ד׳', 'ה׳', 'ו׳', 'ש׳'];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Sunday of the week containing [d].
DateTime weekStart(DateTime d) => DateTime(d.year, d.month, d.day - d.weekday % 7);

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

bool isSaturday(DateTime d) => d.weekday == DateTime.saturday;

String weekdayName(DateTime d) => calWeekdays[d.weekday % 7];
String weekdayLetter(DateTime d) => calWeekdayLetters[d.weekday % 7];

/// "יום ראשון, 13 בדצמבר"
String longDate(DateTime d) => 'יום ${weekdayName(d)}, ${d.day} ב${calMonths[d.month - 1]}';

/// "ראשון 13.12"
String shortDate(DateTime d) => '${weekdayName(d)} ${d.day}.${d.month}';

/// "13–19 בדצמבר" (or across months: "28 בדצמבר – 3 בינואר")
String weekRange(DateTime start) {
  final end = addDays(start, 6);
  if (start.month == end.month) return '${ltrRange('${start.day}–${end.day}')} ב${calMonths[start.month - 1]}';
  return '${start.day} ב${calMonths[start.month - 1]} – ${end.day} ב${calMonths[end.month - 1]}';
}

/// [weekRange] in words, for the computer: "13 עד 19 בדצמבר", "28 בדצמבר עד 3 בינואר".
String weekRangeWords(DateTime start) {
  final end = addDays(start, 6);
  final month = start.month == end.month ? '' : ' ב${calMonths[start.month - 1]}';
  return '${start.day}$month עד ${end.day} ב${calMonths[end.month - 1]}';
}

String monthTitle(DateTime d) => '${calMonths[d.month - 1]} ${d.year}';

String two(int n) => n.toString().padLeft(2, '0');

String hhmm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

String minutesToHhmm(int m) => '${two(m ~/ 60)}:${two(m % 60)}';

int hhmmToMinutes(String s) => int.parse(s.substring(0, 2)) * 60 + int.parse(s.substring(3, 5));

/// "09:30 – 10:00", isolated so it keeps its order in Hebrew text.
String timeRange(DateTime start, DateTime end) => ltrRange(plainTimeRange(start, end));

/// "09:30 – 10:00" for widgets that already lay their text out left to right.
String plainTimeRange(DateTime start, DateTime end) => '${hhmm(start)} – ${hhmm(end)}';

/// "09:30 עד 10:00", for the computer.
String timeRangeWords(DateTime start, DateTime end) => '${hhmm(start)} עד ${hhmm(end)}';

/// "3 תורים", "תור אחד".
String apptCount(int n) => switch (n) {
  0 => 'אין תורים',
  1 => 'תור אחד',
  _ => '$n תורים',
};

String duration(int minutes) {
  if (minutes < 60) return '$minutes דק׳';
  if (minutes == 60) return 'שעה';
  if (minutes == 90) return 'שעה וחצי';
  if (minutes == 120) return 'שעתיים';
  if (minutes % 60 == 0) return '${minutes ~/ 60} שעות';
  return '${minutes ~/ 60}:${two(minutes % 60)} שעות';
}

String shekel(int v) => '₪${formatAmount(v)}';

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  return parts.length == 1 ? parts.first.substring(0, 1) : parts.first.substring(0, 1) + parts.last.substring(0, 1);
}
