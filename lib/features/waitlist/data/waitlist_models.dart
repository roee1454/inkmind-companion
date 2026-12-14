/// Where a person in line stands: still watching for a place, or a freed place was offered to them.
enum WaitlistStatus { watching, offered }

/// The days and hours a person can come, when they wait without a booked appointment.
class WaitlistWindow {
  const WaitlistWindow({
    required this.days,
    required this.from,
    required this.to,
  });

  /// 0 is Sunday, 6 is Saturday.
  final List<int> days;

  /// "HH:mm".
  final String from;
  final String to;
}

/// One person in the waitlist, in line order.
class WaitlistEntry {
  const WaitlistEntry({
    required this.id,
    required this.customerId,
    required this.place,
    required this.status,
    required this.joinedAt,
    this.customerName,
    this.customerPhone,
    this.artistName,
    this.wantedStart,
    this.window,
    this.currentAppointmentStart,
    this.offeredStart,
  });

  final String id;
  final String customerId;
  final int place;
  final WaitlistStatus status;
  final DateTime joinedAt;
  final String? customerName;
  final String? customerPhone;
  final String? artistName;

  /// The earlier slot they would rather have, when they already hold an appointment.
  final DateTime? wantedStart;
  final WaitlistWindow? window;

  /// The appointment they hold now and would give up for [wantedStart].
  final DateTime? currentAppointmentStart;

  /// The freed place offered to them, when [status] is offered.
  final DateTime? offeredStart;

  bool get offered => status == WaitlistStatus.offered;
}
