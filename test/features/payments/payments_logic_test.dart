import 'package:companion/features/payments/data/payment_models.dart';
import 'package:companion/features/payments/logic/payment_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 11, 15, 0);

  DepositRow deposit(DateTime start, {String kind = 'session', String? staff}) =>
      DepositRow(appointmentId: 'a', customerId: 'c', customerName: 'דנה לוי', start: start, amount: 300, kind: kind, status: 'confirmed', staffName: staff);

  test('money is whole shekels with thousands separators', () {
    expect(money(0), '₪0');
    expect(money(950), '₪950');
    expect(money(1250), '₪1,250');
    expect(money(1000000), '₪1,000,000');
  });

  test('an appointment is told relative to today, then by date', () {
    expect(appointmentWhen(DateTime(2026, 12, 11, 16), now: now), 'היום 16:00');
    expect(appointmentWhen(DateTime(2026, 12, 12, 9, 5), now: now), 'מחר 09:05');
    expect(appointmentWhen(DateTime(2026, 12, 10, 18, 30), now: now), 'אתמול 18:30');
    expect(appointmentWhen(DateTime(2026, 12, 20, 11), now: now), '20.12 11:00');
  });

  test('a deposit line names when, what kind and who', () {
    expect(depositSubtitle(deposit(DateTime(2026, 12, 12, 10), staff: 'מיכל לוי'), now: now), 'מחר 10:00 · סשן · מיכל לוי');
    expect(depositSubtitle(deposit(DateTime(2026, 12, 12, 10), kind: 'consultation'), now: now), 'מחר 10:00 · ייעוץ');
    expect(depositKindLabel('touch_up'), 'מגע אחרון');
  });

  test('a computer writes sums with the sign after, and an hour set apart from its date', () {
    expect(sumText(1250), '1,250 ₪');
    expect(deskDepositSubtitle(deposit(DateTime(2026, 12, 20, 11), kind: 'touch_up', staff: 'מיכל לוי'), now: now), '20.12, 11:00 · טאץ׳ אפ · מיכל לוי');
    expect(deskDepositSubtitle(deposit(DateTime(2026, 12, 12, 10)), now: now), 'מחר 10:00 · סשן');
  });

  test('a deposit is overdue once its appointment has started', () {
    expect(depositOverdue(deposit(DateTime(2026, 12, 11, 14)), now: now), isTrue);
    expect(depositOverdue(deposit(DateTime(2026, 12, 11, 16)), now: now), isFalse);
  });

  test('a debt line says what the piece is and where it stands, and when it was last touched', () {
    final d = DebtRow(
      projectId: 'p',
      title: 'פרח על הכתף',
      stage: 'in_progress',
      customerId: 'c',
      customerPhone: '050-123-4567',
      due: 300,
      credit: 0,
      lastSessionAt: DateTime(2026, 12, 9),
    );
    expect(debtSubtitle(d), 'פרח על הכתף · בעבודה');
    expect(debtWhen(d, now: now), 'לפני 2 ימים');
    expect(d.displayName, '050-123-4567', reason: 'a customer without a name is shown by phone');
  });

  test('the search matches the name, the piece, the artist and the phone digits', () {
    expect(matchesQuery('', ['x']), isTrue);
    expect(matchesQuery('דנה', ['דנה לוי', null]), isTrue);
    expect(matchesQuery('שרוול', ['דנה לוי', 'קעקוע שרוול']), isTrue);
    expect(matchesQuery('מיכל', ['דנה לוי'], phone: '050-123-4567'), isFalse);
    expect(matchesQuery('123-45', ['דנה'], phone: '050-123-4567'), isTrue);
    expect(matchesQuery('12', ['דנה'], phone: '050-123-4567'), isFalse, reason: 'fewer than three digits is not a phone search');
  });

  test('the totals add up the lists', () {
    final overview = PaymentsOverview(
      debts: [
        const DebtRow(projectId: 'a', title: 't', stage: 'booked', customerId: 'c', customerPhone: 'p', due: 700, credit: 0),
        const DebtRow(projectId: 'b', title: 't', stage: 'booked', customerId: 'c', customerPhone: 'p', due: 300, credit: 50),
      ],
      deposits: [deposit(now), deposit(now)],
    );
    expect(overview.totalDue, 1000);
    expect(overview.totalCredit, 50);
    expect(overview.totalDeposits, 600);
    expect(overview.isEmpty, isFalse);
    expect(PaymentsOverview.empty.isEmpty, isTrue);
  });
}
