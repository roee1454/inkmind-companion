import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart';
import '../../projects/logic/project_format.dart';
import '../data/payment_models.dart';

/// `₪1,250`
String money(int amount) => '₪${formatAmount(amount)}';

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
