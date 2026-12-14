const _weekdays = ['שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת', 'ראשון'];

String _two(int n) => n.toString().padLeft(2, '0');

/// 14:32.
String clock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// The inbox time label: clock today, "אתמול", the weekday within a week, else the date.
String inboxTime(DateTime? t, DateTime now) {
  if (t == null) return '';
  final local = t.toLocal();
  final days = _day(now).difference(_day(local)).inDays;
  if (days <= 0) return clock(local);
  if (days == 1) return 'אתמול';
  if (days < 7) return _weekdays[local.weekday - 1];
  return '${local.day}.${local.month}';
}

/// The separator above a day's messages.
String dayLabel(DateTime t, DateTime now) {
  final local = t.toLocal();
  final days = _day(now).difference(_day(local)).inDays;
  if (days <= 0) return 'היום';
  if (days == 1) return 'אתמול';
  if (days < 7) return 'יום ${_weekdays[local.weekday - 1]}';
  return '${local.day}.${local.month}.${local.year}';
}

/// "דנה לוי" -> "דל".
String initialsOf(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1);
  return parts.first.substring(0, 1) + parts.last.substring(0, 1);
}
