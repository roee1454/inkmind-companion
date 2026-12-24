import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart';
import '../../projects/logic/project_format.dart';
import '../../projects/data/project_models.dart' show FinancePayment;
import '../data/payment_models.dart';

/// `₪1,250`
String money(int amount) => '₪${formatAmount(amount)}';

/// `1,250 ₪`: how a computer's page writes every sum, the way a ledger's amounts are drawn.
String sumText(int amount) => '${formatAmount(amount)} ₪';

/// Payments that wait for somebody to check them, in words; null when none do.
String? waitingText(List<FinancePayment> payments, {String Function(int amount) sum = money}) {
  final waiting = payments.where((p) => p.status == 'pending_verification').toList();
  return switch (waiting.length) {
    0 => null,
    1 => 'תשלום של ${sum(waiting.first.amount)} מחכה לאימות ועדיין לא נספר ביתרה.',
    final n => '$n תשלומים (${sum(waiting.fold(0, (s, p) => s + p.amount))}) מחכים לאימות ועדיין לא נספרים ביתרה.',
  };
}

/// One line under a debtor's name: the piece and where it stands, `קעקוע שרוול · בעבודה`.
String debtSubtitle(DebtRow d) => [d.title, stageLabel(d.stage)].where((s) => s.trim().isNotEmpty).join(' · ');

/// When the debt was last touched, short enough for a corner of the row: the last session, else the next appointment.
String? debtWhen(DebtRow d, {DateTime? now}) {
  if (d.lastSessionAt != null) return agoText(d.lastSessionAt!, now: now);
  if (d.nextAppointmentAt != null) return 'תור ${dayMonth(d.nextAppointmentAt!)}';
  return null;
}

String depositKindLabel(String kind) => switch (kind) {
  'consultation' => 'ייעוץ',
  'touch_up' => 'מגע אחרון',
  _ => 'סשן',
};

/// `היום 16:00`, `מחר 11:30`, `אתמול 09:00` or `14.12 16:00`.
String appointmentWhen(DateTime start, {DateTime? now}) {
  final l = start.toLocal();
  final n = now ?? DateTime.now();
  final days = DateTime(l.year, l.month, l.day).difference(DateTime(n.year, n.month, n.day)).inDays;
  final time = '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  return switch (days) {
    0 => 'היום $time',
    1 => 'מחר $time',
    -1 => 'אתמול $time',
    _ => '${dayMonth(l)} $time',
  };
}

/// One line under a deposit's name: when, what kind and the artist.
String depositSubtitle(DepositRow d, {DateTime? now}) => [
  appointmentWhen(d.start, now: now),
  depositKindLabel(d.kind),
  if ((d.staffName ?? '').isNotEmpty) d.staffName!,
].join(' · ');

/// The appointment of a deposit on a computer's page: `16.12, 10:00`, with a comma between a date and an hour so the two numbers do
/// not run together.
String deskDepositWhen(DepositRow d, {DateTime? now}) => appointmentWhen(d.start, now: now).replaceFirstMapped(RegExp(r'^([\d.]+) '), (m) => '${m[1]}, ');

/// [depositSubtitle] on a computer's page, where a kind of appointment is called what the projects and the calendar call it.
String deskDepositSubtitle(DepositRow d, {DateTime? now}) => [
  deskDepositWhen(d, now: now),
  kindLabel(d.kind),
  if ((d.staffName ?? '').isNotEmpty) d.staffName!,
].join(' · ');

/// The appointment is already behind us but nobody closed it, and the deposit never came.
bool depositOverdue(DepositRow d, {DateTime? now}) => d.start.isBefore(now ?? DateTime.now());

/// Whether a row matches the search box: name, phone digits, piece title or artist.
bool matchesQuery(String query, Iterable<String?> texts, {String? phone}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  for (final t in texts) {
    if ((t ?? '').toLowerCase().contains(q)) return true;
  }
  final digits = q.replaceAll(RegExp(r'\D'), '');
  return digits.length >= 3 && (phone ?? '').replaceAll(RegExp(r'\D'), '').contains(digits);
}
