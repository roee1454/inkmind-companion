import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../logic/artist_move.dart';
import '../logic/calendar_format.dart';
import 'calendar_models.dart';

/// How the customer paid at the end of a session (`CloseSessionDto.payments`).
enum PayMethod {
  cash('cash', 'מזומן'),
  bit('bit', 'ביט'),
  bankTransfer('bank_transfer', 'העברה בנקאית');

  const PayMethod(this.value, this.label);
  final String value;
  final String label;
}

/// What `POST /appointments/:id/artist` answered: the appointment as it stands, whether its project went along, and what
/// the customer heard.
typedef ArtistMove = ({Appointment appointment, bool projectMoved, CustomerTold told});

/// Everything the calendar asks the server. Screens never see the generated DTOs.
class CalendarRepository {
  CalendarRepository(this._api);
  final InkmindApi _api;

  final Map<String, CalCustomer> _customers = {};

  AppointmentsApi get _appointments => _api.getAppointmentsApi();

  /// Appointments that start in [from, to), with the customers' names filled in.
  Future<List<Appointment>> appointments({required DateTime from, required DateTime to}) => guard(() async {
    final dtos = (await _appointments.appointmentsControllerList(from: from.toUtc(), to: to.toUtc())).data!;
    await _loadNames({for (final d in dtos) d.customerId});
    return [for (final d in dtos) _appointment(d)];
  });

  /// Every appointment of a customer or of a project, or an artist's from [from] on, newest first.
  Future<List<Appointment>> related({String? customerId, String? projectId, String? staffId, DateTime? from}) => guard(() async {
    final dtos = (await _appointments.appointmentsControllerList(customerId: customerId, projectId: projectId, staffId: staffId, from: from?.toUtc())).data!;
    await _loadNames({for (final d in dtos) d.customerId});
    return [for (final d in dtos) _appointment(d)]..sort((a, b) => b.start.compareTo(a.start));
  });

  Future<Appointment> appointment(String id) => guard(() async {
    final d = (await _appointments.appointmentsControllerGet(id: id)).data!;
    await _loadNames({d.customerId});
    return _appointment(d);
  });

  Future<List<TimeBlock>> timeBlocks({required DateTime from, required DateTime to}) => guard(() async {
    final dtos = (await _api.getTimeBlocksApi().timeBlocksControllerList(from: from.toUtc(), to: to.toUtc())).data!;
    return [for (final d in dtos) _block(d)];
  });

  Future<List<Closure>> closures() => guard(() async {
    final dtos = (await _api.getClosuresApi().closuresControllerList()).data!;
    return [
      for (final d in dtos)
        Closure(
          id: d.id,
          day: dateOnly(DateTime.parse(d.date)),
          reason: d.reason ?? 'הסטודיו סגור',
          recurring: d.isRecurring,
          fromHebcal: d.source_.value == 'hebcal',
        ),
    ];
  });

  Future<List<CalStaff>> staff() => guard(() async {
    final dtos = (await _api.getStaffApi().staffControllerList()).data!;
    return [
      for (final s in dtos)
        if (s.active && !s.invitePending)
          CalStaff(
            id: s.id,
            name: s.name,
            workHours: [for (final w in s.workHours) WorkWindow(dayOfWeek: w.dayOfWeek, start: WorkWindow.parse(w.startTime), end: WorkWindow.parse(w.endTime))],
          ),
    ];
  });

  /// Whether any artist connected Google Calendar.
  Future<bool> googleConnected() => guard(() async => (await _api.getGoogleCalendarApi().googleCalendarControllerConnections()).data!.isNotEmpty);

  Future<List<CalCustomer>> customers({String? query}) => guard(() async {
    final page = (await _api.getCustomersApi().customersControllerList(q: query, limit: 30)).data!;
    final out = [for (final c in page.items) CalCustomer(id: c.id, name: c.name ?? c.phone, phone: c.phone)];
    for (final c in out) {
      _customers[c.id] = c;
    }
    return out;
  });

  Future<Appointment> setStatus(String id, ApptStatus status) => guard(() async {
    final d = (await _appointments.appointmentsControllerUpdate(
      id: id,
      updateAppointmentDto: UpdateAppointmentDto(status: UpdateAppointmentDtoStatusEnum.values.firstWhere((e) => e.value == status.value)),
    )).data!;
    return _appointment(d);
  });

  /// Moves the appointment to [start]. [allowException] books over a conflict or outside hours; [notifyCustomer] sends the
  /// customer the new time. It is always sent: the server tells the customer when it is left out.
  Future<Appointment> reschedule(String id, DateTime start, {bool allowException = false, bool notifyCustomer = false}) => guard(() async {
    final d = (await _appointments.appointmentsControllerUpdate(
      id: id,
      updateAppointmentDto: UpdateAppointmentDto(startTime: start.toUtc(), allowException: allowException ? true : null, notifyCustomer: notifyCustomer),
    )).data!;
    return _appointment(d);
  });

  /// [changes] holds only what changed, by the server's keys. A plain map: the generated client leaves out a null, and a
  /// price is cleared by sending null.
  Future<Appointment> edit(String id, Map<String, Object?> changes) => guard(() async {
    final r = await _api.dio.patch<Object?>('/v1/appointments/$id', data: changes);
    return _appointment(AppointmentDtoOutput.fromJson(Map<String, dynamic>.from(r.data! as Map)));
  });

  /// Hands the appointment to [staffId], at [start] when the time changes too. The server checks that artist's calendar
  /// (409 `artist_not_available` unless [allowException]), moves the Google event and tells the team; [moveProject] makes
  /// them the project's artist as well, and [notifyCustomer] tells the customer and asks whether it suits them.
  Future<ArtistMove> moveToArtist(
    String id, {
    required String staffId,
    DateTime? start,
    bool allowException = false,
    bool moveProject = false,
    bool notifyCustomer = false,
  }) => guard(() async {
    final r = (await _appointments.appointmentArtistControllerMove(
      id: id,
      moveAppointmentToArtistDto: MoveAppointmentToArtistDto(
        staffId: staffId,
        startTime: start?.toUtc(),
        allowException: allowException ? true : null,
        moveProject: moveProject ? true : null,
        notifyCustomer: notifyCustomer,
      ),
    )).data!;
    // The answer's appointment has the fields of any other, under a generated name of its own.
    final d = AppointmentDtoOutput.fromJson(r.appointment.toJson());
    return (appointment: _appointment(d), projectMoved: r.projectMoved, told: CustomerTold.parse(r.customerTold.value));
  });

  Future<Appointment> create({
    required String customerId,
    required String staffId,
    required DateTime start,
    required int minutes,
    required ApptKind kind,
    String? projectId,
    int? priceMin,
    int? priceMax,
    int? deposit,
    bool depositPaid = false,
    String? notes,
    bool allowException = false,
  }) => guard(() async {
    final d = (await _appointments.appointmentsControllerCreate(
      createAppointmentDto: CreateAppointmentDto(
        customerId: customerId,
        projectId: projectId,
        staffId: staffId,
        startTime: start.toUtc(),
        durationMinutes: minutes,
        kind: CreateAppointmentDtoKindEnum.values.firstWhere((e) => e.value == kind.value),
        priceMin: priceMin,
        priceMax: priceMax,
        depositAmount: deposit,
        depositPaid: deposit == null ? null : depositPaid,
        notes: (notes ?? '').trim().isEmpty ? null : notes!.trim(),
        allowException: allowException ? true : null,
        status: CreateAppointmentDtoStatusEnum.confirmed,
      ),
    )).data!;
    await _loadNames({d.customerId});
    return _appointment(d);
  });

  /// Completes a session with its final price (or "no charge") and what was paid now. Returns the appointment as it is after.
  Future<Appointment> closeSession(String id, {int? finalPrice, required bool chargeWaived, PayMethod? method, int paidNow = 0}) => guard(() async {
    await _api.getPaymentsApi().paymentsControllerCloseSession(
      id: id,
      closeSessionDto: CloseSessionDto(
        finalPrice: chargeWaived ? null : finalPrice,
        chargeWaived: chargeWaived,
        payments: [
          if (!chargeWaived && method != null && paidNow > 0)
            CloseSessionDtoPaymentsInner(method: CloseSessionDtoPaymentsInnerMethodEnum.values.firstWhere((e) => e.value == method.value), amount: paidNow),
        ],
        completesProject: false,
      ),
    );
    final d = (await _appointments.appointmentsControllerGet(id: id)).data!;
    return _appointment(d);
  });

  Future<TimeBlock> createBlock({required String staffId, required DateTime start, required DateTime end, String? reason}) => guard(() async {
    final d = (await _api.getTimeBlocksApi().timeBlocksControllerCreate(
      createTimeBlockDto: CreateTimeBlockDto(staffId: staffId, startTime: start.toUtc(), endTime: end.toUtc(), reason: (reason ?? '').trim().isEmpty ? null : reason!.trim()),
    )).data!;
    return _block(d);
  });

  Future<void> removeBlock(String id) => guard(() async => _api.getTimeBlocksApi().timeBlocksControllerRemove(id: id));

  /// Pushes the appointment to the artist's Google calendar again. Returns the status after.
  Future<GoogleSync?> retryGoogleSync(String id) => guard(() async {
    final r = (await _api.getGoogleCalendarApi().googleCalendarControllerRetry(id: id)).data!;
    return GoogleSync.parse(r.syncStatus?.value);
  });

  // ── mapping ──

  /// The server's appointment carries the customer id and, for leads, a name; the rest is looked up once.
  Future<void> _loadNames(Set<String> ids) async {
    final missing = [for (final id in ids) if (!_customers.containsKey(id)) id];
    if (missing.isEmpty) return;
    try {
      final page = (await _api.getCustomersApi().customersControllerList(limit: 200)).data!;
      for (final c in page.items) {
        _customers[c.id] = CalCustomer(id: c.id, name: c.name ?? c.phone, phone: c.phone);
      }
    } catch (_) {
      // Names are a convenience: the calendar still works without them.
    }
    for (final id in missing.where((id) => !_customers.containsKey(id))) {
      try {
        final c = (await _api.getCustomersApi().customersControllerGet(id: id)).data!;
        _customers[id] = CalCustomer(id: id, name: c.name ?? c.phone, phone: c.phone);
      } catch (_) {}
    }
  }

  Appointment _appointment(AppointmentDtoOutput d) {
    final customer = _customers[d.customerId];
    final pos = d.projectPosition;
    return Appointment(
      id: d.id,
      customerId: d.customerId,
      staffId: d.staffId,
      staffName: d.staffName,
      clientName: customer?.name ?? d.leadName ?? 'לקוח',
      participant: d.participant,
      clientPhone: customer?.phone ?? d.leadPhone,
      start: d.startTime.toLocal(),
      minutes: d.durationMinutes,
      kind: ApptKind.parse(d.kind.value),
      status: ApptStatus.parse(d.status.value),
      chatId: d.chatId,
      style: d.style,
      priceMin: d.priceMin,
      priceMax: d.priceMax,
      finalPrice: d.finalPrice,
      chargeWaived: d.chargeWaived,
      deposit: d.depositAmount,
      hasDeposit: d.hasDeposit,
      notes: d.notes,
      isException: d.isException,
      fromBot: d.source_?.value == 'ai_bot',
      healthSigned: d.healthDeclarationSigned,
      sync: GoogleSync.parse(d.googleSyncStatus?.value),
      sessionNumber: pos?.sessionNumber,
      sessionCount: pos?.sessionCount,
      projectId: d.projectId,
    );
  }

  TimeBlock _block(TimeBlockDtoOutput d) => TimeBlock(
    id: d.id,
    staffId: d.staffId,
    staffName: null,
    start: d.startTime.toLocal(),
    end: d.endTime.toLocal(),
    reason: d.reason ?? 'חסימת זמן',
    conflicts: d.conflictingAppointments,
  );
}

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) => CalendarRepository(ref.watch(apiClientProvider).api));
