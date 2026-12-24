import '../../../ui/ui.dart' show AppointmentStatus, StatusTone, EventStatus;
import '../../onboarding/data/onboarding_models.dart' show WorkWindow;
import '../logic/calendar_format.dart';

export '../../onboarding/data/onboarding_models.dart' show WorkWindow;

/// `AppointmentKind` on the server.
enum ApptKind {
  consultation('consultation', 'ייעוץ'),
  session('session', 'סשן קעקוע'),
  touchUp('touch_up', 'מגע אחרון');

  const ApptKind(this.value, this.label);
  final String value;
  final String label;

  /// Consultations may complete without a price; sessions and touch-ups go through "close session".
  bool get billable => this != ApptKind.consultation;

  static ApptKind parse(String? v) => values.firstWhere((k) => k.value == v, orElse: () => ApptKind.session);
}

/// `AppointmentStatus` on the server (`STATUS_LABELS` in appointment.rules.ts).
enum ApptStatus {
  pending('pending', 'ממתין'),
  confirmed('confirmed', 'אושר'),
  cancelled('cancelled', 'בוטל'),
  completed('completed', 'הושלם'),
  noShow('no_show', 'לא הגיע');

  const ApptStatus(this.value, this.label);
  final String value;
  final String label;

  static ApptStatus parse(String? v) => values.firstWhere((s) => s.value == v, orElse: () => ApptStatus.pending);

  StatusTone get tone => switch (this) {
    ApptStatus.pending => StatusTone.warning,
    ApptStatus.confirmed => StatusTone.success,
    ApptStatus.cancelled => StatusTone.danger,
    ApptStatus.noShow => StatusTone.danger,
    ApptStatus.completed => StatusTone.neutral,
  };

  AppointmentStatus get cardStatus => switch (this) {
    ApptStatus.pending => AppointmentStatus.pending,
    ApptStatus.confirmed => AppointmentStatus.confirmed,
    ApptStatus.cancelled => AppointmentStatus.cancelled,
    ApptStatus.completed => AppointmentStatus.completed,
    ApptStatus.noShow => AppointmentStatus.noShow,
  };

  EventStatus get eventStatus => switch (this) {
    ApptStatus.pending => EventStatus.pending,
    ApptStatus.cancelled || ApptStatus.noShow => EventStatus.cancelled,
    _ => EventStatus.confirmed,
  };

  /// `MANUAL_APPOINTMENT_TRANSITIONS` from appointment.rules.ts: what staff may change this status to by hand.
  List<ApptStatus> get manualTargets => switch (this) {
    ApptStatus.pending => [ApptStatus.confirmed, ApptStatus.cancelled, ApptStatus.completed, ApptStatus.noShow],
    ApptStatus.confirmed => [ApptStatus.pending, ApptStatus.completed, ApptStatus.noShow, ApptStatus.cancelled],
    ApptStatus.completed => [ApptStatus.confirmed, ApptStatus.noShow],
    ApptStatus.noShow => [ApptStatus.confirmed, ApptStatus.completed, ApptStatus.cancelled],
    ApptStatus.cancelled => [ApptStatus.pending, ApptStatus.confirmed],
  };
}

/// `GoogleSyncStatus` on the server.
enum GoogleSync {
  synced('synced'),
  pending('pending'),
  pushFailed('push_failed');

  const GoogleSync(this.value);
  final String value;

  static GoogleSync? parse(String? v) {
    for (final s in values) {
      if (s.value == v) return s;
    }
    return null;
  }
}

/// One appointment as the calendar needs it. Times are local.
class Appointment {
  const Appointment({
    required this.id,
    required this.customerId,
    required this.staffId,
    required this.staffName,
    required this.clientName,
    this.participant,
    required this.clientPhone,
    required this.start,
    required this.minutes,
    required this.kind,
    required this.status,
    this.chatId,
    this.style,
    this.priceMin,
    this.priceMax,
    this.finalPrice,
    this.chargeWaived = false,
    this.deposit,
    this.hasDeposit = false,
    this.notes,
    this.isException = false,
    this.fromBot = false,
    this.healthSigned = false,
    this.sync,
    this.sessionNumber,
    this.sessionCount,
    this.projectId,
  });

  final String id;

  /// The project this appointment belongs to (every appointment has one on the server); its title comes from the projects board.
  final String? projectId;
  final String customerId;
  final String? staffId;
  final String? staffName;
  final String clientName;

  /// Who is tattooed when it is not the customer ("הבן שלי", "נועה"): the customer booked for them.
  final String? participant;

  /// The customer, and who the appointment is for when it is someone else.
  String get forWhom => participant == null ? clientName : '$clientName · בשביל $participant';
  final String? clientPhone;
  final DateTime start;
  final int minutes;
  final ApptKind kind;
  final ApptStatus status;
  final String? chatId;

  /// The customer's description of the piece (`style` on the server).
  final String? style;
  final int? priceMin, priceMax, finalPrice, deposit;
  final bool chargeWaived;

  /// A verified deposit exists in the payments ledger.
  final bool hasDeposit;
  final String? notes;

  /// Booked outside working hours or on a closure on purpose.
  final bool isException;
  final bool fromBot;
  final bool healthSigned;
  final GoogleSync? sync;
  final int? sessionNumber, sessionCount;

  DateTime get day => dateOnly(start);
  DateTime get end => start.add(Duration(minutes: minutes));
  int get startMinutes => start.hour * 60 + start.minute;
  String get startText => hhmm(start);
  /// Isolated, for Hebrew text.
  String get range => timeRange(start, end);

  /// For widgets that set their own left-to-right direction (the appointment card).
  String get plainRange => plainTimeRange(start, end);

  /// "11:20 עד 13:50", on a computer.
  String get wordsRange => timeRangeWords(start, end);
  String get initials => initialsOf(clientName);
  String get artist => staffName ?? 'ללא אמן';

  /// What the card shows under the name.
  String get service => '${kind.label} · $artist';

  bool get isOpen => status == ApptStatus.pending || status == ApptStatus.confirmed;

  /// "מפגש 2 מתוך 3", when the appointment belongs to a project with several sessions.
  /// What this is within its project, then the project: `סשן 2 מתוך 3 · פרח על הכתף`, `ייעוץ · ציור על הצלע`. Null without a
  /// title (the projects board has not loaded, or the project is not one the viewer sees).
  String? projectLine(String? title) {
    final t = title?.trim();
    if (t == null || t.isEmpty) return null;
    return '$what · $t';
  }

  /// Which appointment of its project this is: `סשן 2 מתוך 3`, `ייעוץ`.
  String get what {
    final n = sessionNumber, count = sessionCount;
    if (kind != ApptKind.session || n == null) return kind.label;
    return count != null && count >= 2 && count >= n ? 'סשן $n מתוך $count' : 'סשן $n';
  }

  /// A confirmed session or touch-up whose start has passed: it happened, and waits for its final price.
  bool awaitingClose(DateTime now) => status == ApptStatus.confirmed && kind.billable && !start.isAfter(now);

  String? get position => sessionNumber == null || sessionCount == null || sessionCount! < 2 ? null : 'מפגש $sessionNumber מתוך $sessionCount';
}

/// `TimeBlock` on the server: an artist's time held without a customer.
class TimeBlock {
  const TimeBlock({required this.id, required this.staffId, required this.staffName, required this.start, required this.end, required this.reason, this.conflicts = 0});

  final String id;
  final String staffId;
  final String? staffName;
  final DateTime start;
  final DateTime end;
  final String reason;

  /// `conflictingAppointments`: active appointments of the artist inside the block.
  final int conflicts;

  DateTime get day => dateOnly(start);
  int get startMinutes => start.hour * 60 + start.minute;
  int get endMinutes => end.difference(dateOnly(start)).inMinutes;
  String get range => timeRange(start, end);
  String get plainRange => plainTimeRange(start, end);
  String get wordsRange => timeRangeWords(start, end);
}

/// `Closure` on the server: a whole day the studio is closed.
class Closure {
  const Closure({required this.id, required this.day, required this.reason, this.recurring = false, this.fromHebcal = false});
  final String id;
  final DateTime day;
  final String reason;
  final bool recurring;
  final bool fromHebcal;
}

/// An artist: who the calendar can be filtered by and whose hours the free slots follow.
class CalStaff {
  const CalStaff({required this.id, required this.name, required this.workHours});
  final String id;
  final String name;
  final List<WorkWindow> workHours;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  /// The working window of [day], or null when the artist does not work that day. An artist with no hours set at all
  /// works Sunday to Friday, 10:00-19:00.
  (int, int)? hoursOn(DateTime day) {
    if (workHours.isEmpty) return isSaturday(day) ? null : (600, 1140);
    final w = workHours.where((w) => w.dayOfWeek == day.weekday % 7).toList();
    if (w.isEmpty) return null;
    final from = w.map((e) => e.start.hour * 60 + e.start.minute).reduce((a, b) => a < b ? a : b);
    final to = w.map((e) => e.end.hour * 60 + e.end.minute).reduce((a, b) => a > b ? a : b);
    return (from, to);
  }
}

/// A customer to pick when booking.
class CalCustomer {
  const CalCustomer({required this.id, required this.name, required this.phone});
  final String id;
  final String name;
  final String phone;
}

/// A time of day offered when booking or moving: [taken] is crossed out.
class SlotOption {
  const SlotOption(this.minutes, {this.taken = false});
  final int minutes;
  final bool taken;
  String get text => minutesToHhmm(minutes);
}

/// One line of a day's agenda: an appointment or a time block.
class AgendaEntry {
  const AgendaEntry.appt(Appointment this.appt) : block = null;
  const AgendaEntry.block(TimeBlock this.block) : appt = null;
  final Appointment? appt;
  final TimeBlock? block;
  int get startMinutes => appt?.startMinutes ?? block!.startMinutes;
  int get endMinutes => appt != null ? appt!.startMinutes + appt!.minutes : block!.endMinutes;
}

/// Everything the calendar shows for the loaded window.
class CalendarData {
  const CalendarData({
    required this.appointments,
    required this.blocks,
    required this.closures,
    required this.staff,
    this.googleConnected,
    this.offline = false,
  });

  final List<Appointment> appointments;
  final List<TimeBlock> blocks;
  final List<Closure> closures;
  final List<CalStaff> staff;

  /// Whether any artist connected a Google calendar; null when the server could not say.
  final bool? googleConnected;

  /// The last refresh failed, so these are the ones kept from before.
  final bool offline;

  CalendarData copyWith({List<Appointment>? appointments, List<TimeBlock>? blocks, bool? offline, List<Closure>? closures}) => CalendarData(
    appointments: appointments ?? this.appointments,
    blocks: blocks ?? this.blocks,
    closures: closures ?? this.closures,
    staff: staff,
    googleConnected: googleConnected,
    offline: offline ?? this.offline,
  );

  Closure? closureOn(DateTime d) {
    for (final c in closures) {
      if (sameDay(c.day, d)) return c;
    }
    return null;
  }

  bool isClosed(DateTime d) => closureOn(d) != null || isSaturday(d);

  /// An artist's first name, or the whole name when another artist has the same first one.
  String shortName(CalStaff s) => staff.where((o) => o.firstName == s.firstName).length > 1 ? s.name : s.firstName;

  CalStaff? staffById(String? id) => staff.where((s) => s.id == id).firstOrNull;

  List<Appointment> appointmentsOn(DateTime d, {String? staffId}) =>
      [for (final a in appointments) if (sameDay(a.day, d) && (staffId == null || a.staffId == staffId)) a]..sort((a, b) => a.start.compareTo(b.start));

  List<TimeBlock> blocksOn(DateTime d, {String? staffId}) =>
      [for (final b in blocks) if (sameDay(b.day, d) && (staffId == null || b.staffId == staffId)) b]..sort((a, b) => a.start.compareTo(b.start));

  List<AgendaEntry> agendaOn(DateTime d, {String? staffId}) => [
    for (final a in appointmentsOn(d, staffId: staffId)) AgendaEntry.appt(a),
    for (final b in blocksOn(d, staffId: staffId)) AgendaEntry.block(b),
  ]..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

  /// Artists to filter by: active, signed up.
  List<CalStaff> get artists => staff;
}
