import '../../projects/data/project_models.dart';
import '../../projects/logic/booking_logic.dart' show depositsInDoubt, paidAhead;

/// What closing a session comes to: its full price, less what the customer already paid towards the project.
class ClosingSums {
  const ClosingSums({required this.price, this.prepaid = 0, this.onlyDeposit = true, this.kept = 0, this.inDoubt = 0, this.unverified = 0});

  /// From the project's ledger, not from the appointment: a deposit may have been paid on the consultation or on an earlier
  /// session, and one the bot collected has no amount on the appointment. [last] says the project ends with this session.
  factory ClosingSums.of(ProjectFinance f, {required String appointmentId, required int price, required bool last}) {
    int deposits(bool Function(FinancePayment) which) => f.payments.where((p) => p.kind == 'deposit' && which(p)).fold(0, (sum, p) => sum + p.amount);
    final doubt = depositsInDoubt(f);
    final paid = deposits((p) => p.status == 'verified') - doubt;
    final own = deposits((p) => p.status == 'verified' && p.appointmentId == appointmentId);
    // An earlier session that is still owed for eats the credit; the deposit of this very session comes off it all the same.
    final ahead = paidAhead(f) > own ? paidAhead(f) : own;
    final held = f.depositApplication == 'last_session' && !last ? (ahead < paid ? ahead : paid) : 0;
    return ClosingSums(
      price: price,
      prepaid: ahead - held,
      onlyDeposit: ahead <= paid,
      kept: held,
      inDoubt: f.credit < doubt ? f.credit : doubt,
      unverified: deposits((p) => p.status == 'pending_verification'),
    );
  }

  final int price;

  /// Comes off the price now.
  final int prepaid;

  /// All of [prepaid] is deposits, with no other payment in it.
  final bool onlyDeposit;

  /// Deposits the studio takes off the project's last session, which this one is not.
  final int kept;

  /// Deposits of appointments that did not take place: the studio may have kept them, so they are not taken off.
  final int inDoubt;

  /// Deposits whose proof nobody approved yet.
  final int unverified;

  /// Left to collect.
  int get due => price > prepaid ? price - prepaid : 0;

  /// The customer has already paid for all of it.
  bool get covered => price > 0 && due == 0;
}
