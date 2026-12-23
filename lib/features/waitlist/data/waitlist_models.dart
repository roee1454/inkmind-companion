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
    this.conversationId,
    this.artistId,
    this.artistName,
    this.wantedStart,
    this.window,
    this.currentAppointmentId,
    this.currentAppointmentStart,
    this.projectId,
    this.projectTitle,
    this.offeredStart,
  });

  final String id;
  final String customerId;
  final int place;
  final WaitlistStatus status;
  final DateTime joinedAt;
  final String? customerName;
  final String? customerPhone;

  /// The customer's conversation, when they have one.
  final String? conversationId;

  /// The artist they wait for; null when any artist will do.
  final String? artistId;
  final String? artistName;

  /// The time they wait for: the exact slot when they hold an appointment, else the day first asked for, with the
  /// hours in [window].
  final DateTime? wantedStart;
  final WaitlistWindow? window;

  /// The appointment they hold now and would give up for [wantedStart].
  final String? currentAppointmentId;
  final DateTime? currentAppointmentStart;

  /// The piece: of [currentAppointmentId] when there is one, else the one the conversation is about.
  final String? projectId;
  final String? projectTitle;

  /// The freed place offered to them, when [status] is offered.
  final DateTime? offeredStart;

  bool get offered => status == WaitlistStatus.offered;
}
