import 'package:companion/features/payments/logic/closing_sums.dart';
import 'package:companion/features/projects/data/project_models.dart';
import 'package:flutter_test/flutter_test.dart';

FinanceAppt _appt(String id, {String kind = 'session', String status = 'confirmed', int? price}) =>
    FinanceAppt(id: id, kind: kind, status: status, start: DateTime(2026, 12, 6), chargeWaived: false, finalPrice: price);

FinancePayment _paid(int amount, {String? on, String kind = 'deposit', String status = 'verified'}) =>
    FinancePayment(id: 'p-$on-$amount-$kind-$status', appointmentId: on, kind: kind, method: 'other', amount: amount, status: status);

ProjectFinance _finance(List<FinanceAppt> appointments, List<FinancePayment> payments, {String policy = 'first_session'}) {
  final billed = appointments.where((a) => a.status == 'completed').fold(0, (t, a) => t + (a.finalPrice ?? 0));
  final paid = payments.where((p) => p.status == 'verified').fold(0, (t, p) => t + p.amount);
  return ProjectFinance(
    billed: billed,
    paid: paid,
    refunded: 0,
    due: billed > paid ? billed - paid : 0,
    credit: paid > billed ? paid - billed : 0,
    appointments: appointments,
    payments: payments,
    depositApplication: policy,
  );
}

void main() {
  final consultation = _appt('c', kind: 'consultation', status: 'completed');
  ClosingSums close(ProjectFinance f, int price, {bool last = false}) => ClosingSums.of(f, appointmentId: 's', price: price, last: last);

  test('the deposit of the consultation comes off the first session', () {
    final s = close(_finance([consultation, _appt('s')], [_paid(100, on: 'c')]), 1200);
    expect((s.prepaid, s.due, s.onlyDeposit), (100, 1100, true));
  });

  test("the session's own deposit comes off, also when the project still owes for an earlier one", () {
    expect(close(_finance([_appt('s')], [_paid(200, on: 's')]), 1000).due, 800);
    final owing = _finance([_appt('a', status: 'completed', price: 1000), _appt('s')], [_paid(700, on: 'a', kind: 'payment'), _paid(200, on: 's')]);
    expect(close(owing, 1000).due, 800);
  });

  test('a deposit used on an earlier session is not taken off twice', () {
    final f = _finance([consultation, _appt('a', status: 'completed', price: 1200), _appt('s')], [_paid(100, on: 'c'), _paid(1100, on: 'a', kind: 'payment')]);
    expect(close(f, 1200).due, 1200);
  });

  test('a deposit larger than the price leaves nothing to collect', () {
    final s = close(_finance([_appt('s')], [_paid(500, on: 's')]), 300);
    expect((s.due, s.covered), (0, true));
    expect(close(_finance([_appt('s')], []), 0).covered, isFalse);
  });

  test('money paid ahead that is not a deposit is named as such', () {
    final s = close(_finance([_appt('s')], [_paid(100, on: 's'), _paid(50, kind: 'payment')]), 1000);
    expect((s.prepaid, s.onlyDeposit), (150, false));
  });

  test('a studio that takes the deposit off the last session keeps it until then', () {
    final f = _finance([consultation, _appt('s')], [_paid(100, on: 'c')], policy: 'last_session');
    expect((close(f, 1000).due, close(f, 1000).kept), (1000, 100));
    expect((close(f, 1000, last: true).due, close(f, 1000, last: true).kept), (900, 0));
  });

  test('a deposit nobody approved, or of an appointment that did not happen, is told and not taken off', () {
    final f = _finance([_appt('x', status: 'cancelled'), _appt('s')], [_paid(150, on: 'x'), _paid(80, on: 's', status: 'pending_verification')]);
    final s = close(f, 1000);
    expect((s.due, s.inDoubt, s.unverified), (1000, 150, 80));
  });
}
