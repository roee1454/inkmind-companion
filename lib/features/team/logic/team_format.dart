import 'package:material_ui/material_ui.dart' show TimeOfDay;

import '../../../ui/ui.dart';
import '../data/team_models.dart';

/// The words the team screen uses for roles, states and times.
String roleLabel(StaffRole role) => switch (role) {
  StaffRole.owner => 'בעלים',
  StaffRole.admin => 'מנהל',
  StaffRole.staff => 'צוות',
};

/// What each role may do, said once under the role picker.
String roleHint(StaffRole role) => switch (role) {
  StaffRole.owner => 'שליטה מלאה בסטודיו. חייב להישאר לפחות בעלים פעיל אחד.',
  StaffRole.admin => 'מזמין צוות, משנה תפקידים ומשבית חברים.',
  StaffRole.staff => 'עובד עם השיחות והיומן, ומעדכן את הפרטים של עצמו.',
};

StatusTone roleTone(StaffRole role) => switch (role) {
  StaffRole.owner => StatusTone.info,
  StaffRole.admin => StatusTone.info,
  StaffRole.staff => StatusTone.neutral,
};

String statusLabel(MemberStatus status) => switch (status) {
  MemberStatus.active => 'פעיל',
  MemberStatus.invited => 'הזמנה ממתינה',
  MemberStatus.inactive => 'מושבת',
};

StatusTone statusTone(MemberStatus status) => switch (status) {
  MemberStatus.active => StatusTone.success,
  MemberStatus.invited => StatusTone.warning,
  MemberStatus.inactive => StatusTone.neutral,
};

/// One or two letters for the avatar: the first of the first and of the last name.
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  return parts.length == 1 ? parts.first.substring(0, 1) : parts.first.substring(0, 1) + parts.last.substring(0, 1);
}

const _days = ['ראשון', 'שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת'];

/// `dayOfWeek` counts from Sunday = 0, as the server sends it.
String dayName(int dayOfWeek) => 'יום ${_days[dayOfWeek.clamp(0, 6)]}';

String _hhmm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "10:00–19:00": numbers read left to right, so callers show it inside an LTR run.
String windowLabel(WorkWindow w) => '${_hhmm(w.start)}–${_hhmm(w.end)}';

/// The working days of a member in week order, one line each (a day with two blocks joins them).
List<(String day, String hours)> weekHours(List<WorkWindow> windows) {
  final byDay = <int, List<WorkWindow>>{};
  for (final w in windows) {
    (byDay[w.dayOfWeek] ??= []).add(w);
  }
  final days = byDay.keys.toList()..sort();
  return [
    for (final d in days)
      (dayName(d), (byDay[d]!..sort((a, b) => _hhmm(a.start).compareTo(_hhmm(b.start)))).map(windowLabel).join('  ·  ')),
  ];
}

/// Sunday to Saturday, each with its shifts in order; a day off has none.
List<(String day, List<WorkWindow> shifts)> fullWeek(List<WorkWindow> windows) => [
  for (var d = 0; d < 7; d++) (_days[d], [for (final w in windows) if (w.dayOfWeek == d) w]..sort((a, b) => _hhmm(a.start).compareTo(_hhmm(b.start)))),
];

/// "10:00" and "עד 19:00", for a place that shows a shift in two lines or in one.
(String from, String to) shiftWords(WorkWindow w) => (_hhmm(w.start), 'עד ${_hhmm(w.end)}');

const _months = ['ינואר', 'פברואר', 'מרץ', 'אפריל', 'מאי', 'יוני', 'יולי', 'אוגוסט', 'ספטמבר', 'אוקטובר', 'נובמבר', 'דצמבר'];

/// "ינואר 2026".
String monthYear(DateTime d) => '${_months[d.toLocal().month - 1]} ${d.toLocal().year}';

/// "12 בינואר 2026".
String fullDate(DateTime d) {
  final l = d.toLocal();
  return '${l.day} ב${_months[l.month - 1]} ${l.year}';
}

/// That the invite is still open, and for how long.
String inviteNotice(TeamMember m, {DateTime? now}) =>
    'ההזמנה נשלחה ועדיין לא אושרה${m.inviteExpiresAt == null ? '' : ' · ${inviteExpiry(m.inviteExpiresAt, now: now)}'}.';

/// A link as people say it: without `https://` and the slash at its end.
String shortUrl(String url) => url.replaceFirst(RegExp(r'^https?://(www\.)?'), '').replaceFirst(RegExp(r'/$'), '');

/// How long an open invite lasts, in words: "עוד 3 ימים", "עוד פחות מיום", "פג תוקף".
String inviteExpiry(DateTime? expiresAt, {DateTime? now}) {
  if (expiresAt == null) return '';
  final left = expiresAt.difference(now ?? DateTime.now());
  if (left.isNegative) return 'פג תוקף';
  if (left.inHours < 24) return 'עוד פחות מיום';
  return 'עוד ${(left.inMinutes / Duration.minutesPerDay).ceil()} ימים';
}

/// What the list's filter control offers.
enum TeamFilter {
  all('הכל'),
  active('פעילים'),
  invited('הוזמנו'),
  inactive('מושבתים');

  const TeamFilter(this.label);
  final String label;

  bool matches(TeamMember m) => switch (this) {
    TeamFilter.all => true,
    TeamFilter.active => m.status == MemberStatus.active,
    TeamFilter.invited => m.status == MemberStatus.invited,
    TeamFilter.inactive => m.status == MemberStatus.inactive,
  };
}

/// Name, e-mail or phone contain the query (digits compared without dashes).
bool matchesQuery(TeamMember m, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final digits = q.replaceAll(RegExp(r'[\s-]'), '');
  return m.name.toLowerCase().contains(q) ||
      m.email.toLowerCase().contains(q) ||
      (digits.isNotEmpty && (m.phone ?? '').replaceAll('-', '').contains(digits));
}
