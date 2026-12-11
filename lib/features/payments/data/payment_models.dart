// What the payments screen needs from the server, free of the generated DTOs. The server has no "all payments" route: the
// ledger lives per project, so the page is built from the leads board (what each project owes) and the appointments
// (deposits that were asked for and not yet received).

/// A project that owes money: one line of `GET /projects/pipeline` with `due > 0`.
class DebtRow {
  const DebtRow({
    required this.projectId,
    required this.title,
    required this.stage,
    required this.customerId,
    required this.customerPhone,
    required this.due,
    required this.credit,
    this.customerName,
    this.conversationId,
    this.staffName,
    this.lastSessionAt,
    this.nextAppointmentAt,
    this.lostReason,
  });

  final String projectId;
  final String title;
  final String stage;
  final String customerId;
  final String? customerName;
  final String customerPhone;
  final String? conversationId;
  final String? staffName;
  final DateTime? lastSessionAt;
  final DateTime? nextAppointmentAt;
  final String? lostReason;

  /// Still owed by the customer (never negative).
  final int due;

  /// Paid beyond what was billed so far.
  final int credit;

  String get displayName => (customerName ?? '').trim().isEmpty ? customerPhone : customerName!.trim();
}

/// An open appointment whose deposit was asked for and has not arrived: `depositAmount > 0` and `hasDeposit == false`.
class DepositRow {
  const DepositRow({
    required this.appointmentId,
    required this.customerId,
    required this.customerName,
    required this.start,
    required this.amount,
    required this.kind,
    required this.status,
    this.customerPhone,
    this.chatId,
    this.staffName,
    this.style,
  });

  final String appointmentId;
  final String customerId;
  final String customerName;
  final String? customerPhone;
  final DateTime start;

  /// What was asked for, whole shekels.
  final int amount;

  /// `session`, `consultation` or `touch_up`.
  final String kind;

  /// `pending` (not yet locked in) or `confirmed`.
  final String status;
  final String? chatId;
  final String? staffName;

  /// The customer's description of the piece.
  final String? style;

  bool get confirmed => status == 'confirmed';
}

/// Both lists, as loaded together.
class PaymentsOverview {
  const PaymentsOverview({required this.debts, required this.deposits});

  static const empty = PaymentsOverview(debts: [], deposits: []);

  /// Largest debt first.
  final List<DebtRow> debts;

  /// Soonest appointment first.
  final List<DepositRow> deposits;

  int get totalDue => debts.fold(0, (sum, d) => sum + d.due);
  int get totalCredit => debts.fold(0, (sum, d) => sum + d.credit);
  int get totalDeposits => deposits.fold(0, (sum, d) => sum + d.amount);
  bool get isEmpty => debts.isEmpty && deposits.isEmpty;
}
