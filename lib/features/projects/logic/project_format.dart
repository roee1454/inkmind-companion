import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show initialsOf, phoneDisplay;
import '../data/project_models.dart';

/// The customer's name, or their phone when the bot never got a name.
String customerLabel(String? name, String phone) {
  final n = name?.trim();
  return n == null || n.isEmpty ? phoneDisplay(phone) : n;
}

/// Null when there is no name to take letters from (the avatar then shows a person icon).
String? rowInitials(String? name) {
  final i = initialsOf(name ?? '');
  return i.isEmpty ? null : i;
}

/// `דנה לוי · יובל אברהם`: who it is for and who works on it.
String projectSubtitle(ProjectRow p) {
  final who = customerLabel(p.customerName, p.customerPhone);
  return p.staffName == null ? who : '$who · ${p.staffName}';
}

String kindLabel(String kind) => switch (kind) {
  'consultation' => 'ייעוץ',
  'touch_up' => 'טאץ׳ אפ',
  _ => 'סשן',
};

/// `סשן 2 מתוך 4`, `ייעוץ`, `טאץ׳ אפ`.
String apptLabel(ProjectAppt a) {
  if (a.kind != 'session' || a.sessionNumber == null) return kindLabel(a.kind);
  final n = a.sessionNumber!;
  return a.sessionCount >= n ? 'סשן $n מתוך ${a.sessionCount}' : 'סשן $n';
}

AppointmentStatus apptStatus(String s) => switch (s) {
  'confirmed' => AppointmentStatus.confirmed,
  'cancelled' => AppointmentStatus.cancelled,
  'completed' => AppointmentStatus.completed,
  'no_show' => AppointmentStatus.noShow,
  _ => AppointmentStatus.pending,
};

String apptStatusLabel(String s) => switch (s) {
  'confirmed' => 'מאושר',
  'cancelled' => 'בוטל',
  'completed' => 'הושלם',
  'no_show' => 'לא הגיע',
  _ => 'ממתין',
};

const _weekdays = ['', 'שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת', 'ראשון'];

String _two(int n) => n.toString().padLeft(2, '0');

/// `14:30`
String timeText(DateTime d) {
  final l = d.toLocal();
  return '${_two(l.hour)}:${_two(l.minute)}';
}

/// `17.12`
String shortDate(DateTime d) {
  final l = d.toLocal();
  return '${l.day}.${l.month}';
}

/// `היום · 14:00`, `מחר · 14:00` or `יום ה׳ 17.12 · 14:00`.
String whenText(DateTime d, {DateTime? now}) {
  final l = d.toLocal();
  final n = now ?? DateTime.now();
  final days = DateTime(l.year, l.month, l.day).difference(DateTime(n.year, n.month, n.day)).inDays;
  final day = switch (days) {
    0 => 'היום',
    1 => 'מחר',
    -1 => 'אתמול',
    _ => 'יום ${_weekdays[l.weekday]} ${shortDate(l)}',
  };
  return '$day · ${timeText(l)}';
}

/// `היום`, `אתמול`, `לפני 3 ימים`, `לפני שבוע`, or the date once it is a month old.
String agoText(DateTime d, {DateTime? now}) {
  final l = d.toLocal();
  final n = now ?? DateTime.now();
  final days = DateTime(n.year, n.month, n.day).difference(DateTime(l.year, l.month, l.day)).inDays;
  if (days <= 0) return 'היום';
  if (days == 1) return 'אתמול';
  if (days < 7) return 'לפני $days ימים';
  if (days < 30) return days < 14 ? 'לפני שבוע' : 'לפני ${days ~/ 7} שבועות';
  return shortDate(l);
}

/// `2 מתוך ~4 סשנים` (done of the estimate), `3 סשנים הושלמו`, or null before the first session.
String? progressLabel(ProjectRow p) {
  if (p.estimatedSessions != null) return '${p.sessionsDone} מתוך ~${p.estimatedSessions} סשנים';
  if (p.sessionsDone > 0) return p.sessionsDone == 1 ? 'סשן אחד הושלם' : '${p.sessionsDone} סשנים הושלמו';
  return null;
}

/// 0..1 from the artist's estimate, or null when nobody estimated.
double? progressValue(ProjectRow p) {
  final est = p.estimatedSessions;
  if (est == null || est <= 0) return null;
  return (p.sessionsDone / est).clamp(0.0, 1.0);
}

/// Why a project can be marked lost, in the order the sheet lists them.
const lostReasons = ['price', 'no_response', 'chose_other_studio', 'customer_cancelled', 'no_show', 'other'];

/// Which session the deposit comes off.
String depositApplicationLabel(String v) => switch (v) {
  'first_session' => 'המקדמה מנוכה מהסשן הראשון',
  'last_session' => 'המקדמה מנוכה מהסשן האחרון',
  _ => 'המקדמה מנוכה מהחשבון',
};

/// The line under the page title: how many projects are still open, of all of them.
String openSummary(int open, int total) {
  if (total == 0) return '';
  if (open == 0) return 'אין פרויקטים פתוחים';
  if (open == total) return open == 1 ? 'פרויקט אחד פתוח' : '$open פתוחים';
  return open == 1 ? 'אחד פתוח מתוך $total' : '$open פתוחים מתוך $total';
}
