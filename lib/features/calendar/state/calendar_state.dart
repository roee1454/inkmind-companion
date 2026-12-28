import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../data/calendar_models.dart';
import '../data/calendar_repository.dart';
import '../logic/calendar_filter.dart';
import '../logic/calendar_format.dart';

/// Day / week / month, in the order of the tabs: the first is the rightmost.
enum CalendarView {
  day('יום'),
  week('שבוע'),
  month('חודש');

  const CalendarView(this.label);
  final String label;
}

/// What "now" is. Tests replace it.
final calendarClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Which view, day, month and artist the calendar shows.
class CalendarFocus {
  const CalendarFocus({required this.view, required this.day, required this.month, this.staffId});
  final CalendarView view;
  final DateTime day;

  /// First day of the month the month grid shows.
  final DateTime month;

  /// Null = every artist.
  final String? staffId;

  CalendarFocus copyWith({CalendarView? view, DateTime? day, DateTime? month, Object? staffId = _keep}) => CalendarFocus(
    view: view ?? this.view,
    day: day ?? this.day,
    month: month ?? this.month,
    staffId: identical(staffId, _keep) ? this.staffId : staffId as String?,
  );
  static const Object _keep = Object();

  /// On another day, with the month it is in.
  CalendarFocus on(DateTime d) => copyWith(day: dateOnly(d), month: DateTime(d.year, d.month));

  /// One day, week or month back (-1) or on (1), by the view.
  CalendarFocus stepped(int dir) {
    switch (view) {
      case CalendarView.day:
        return on(addDays(day, dir));
      case CalendarView.week:
        return on(addDays(day, 7 * dir));
      case CalendarView.month:
        final m = DateTime(month.year, month.month + dir);
        return on(DateTime(m.year, m.month, day.day.clamp(1, DateTime(m.year, m.month + 1, 0).day)));
    }
  }
}

final calendarFocusProvider = NotifierProvider<CalendarFocusController, CalendarFocus>(CalendarFocusController.new);

class CalendarFocusController extends Notifier<CalendarFocus> {
  @override
  CalendarFocus build() {
    final today = dateOnly(ref.read(calendarClockProvider)());
    return CalendarFocus(view: CalendarView.day, day: today, month: DateTime(today.year, today.month));
  }

  void setView(CalendarView v) => state = state.copyWith(view: v);

  void pick(DateTime d) => state = state.on(d);

  void openDay(DateTime d) => state = state.on(d).copyWith(view: CalendarView.day);

  void setArtist(String? id) => state = state.copyWith(staffId: id);

  void today() => pick(ref.read(calendarClockProvider)());

  /// Previous (-1) or next (1) day, week or month, by the current view.
  void step(int dir) => state = state.stepped(dir);
}

/// Status, price and project filters from the filter sheet; the artist filter is [CalendarFocus.staffId].
final calendarFiltersProvider = NotifierProvider<CalendarFiltersController, CalendarFilters>(CalendarFiltersController.new);

class CalendarFiltersController extends Notifier<CalendarFilters> {
  @override
  CalendarFilters build() => const CalendarFilters();

  static Set<T> _flip<T>(Set<T> set, T v) => set.contains(v) ? ({...set}..remove(v)) : {...set, v};

  void toggleStatus(ApptStatus s) => state = state.copyWith(statuses: _flip(state.statuses, s));
  void togglePrice(PriceBand b) => state = state.copyWith(prices: _flip(state.prices, b));
  void toggleProject(String id) => state = state.copyWith(projectIds: _flip(state.projectIds, id));

  /// Clears the status, the price and the projects. On a computer the artist has a control of their own beside the filter.
  void clear() => state = const CalendarFilters();

  /// Clears every filter, the artist too.
  void clearAll() {
    state = const CalendarFilters();
    ref.read(calendarFocusProvider.notifier).setArtist(null);
  }
}

/// The days that are loaded: the month grid's weeks with a week to spare on both sides. Only changes with the month.
final calendarWindowProvider = Provider<({DateTime from, DateTime to})>((ref) {
  final m = ref.watch(calendarFocusProvider.select((f) => f.month));
  final first = weekStart(DateTime(m.year, m.month));
  final last = weekStart(DateTime(m.year, m.month + 1, 0));
  return (from: addDays(first, -7), to: addDays(last, 14));
});

// A failed first load shows its own retry button, so Riverpod must not keep retrying behind it.
final calendarDataProvider = AsyncNotifierProvider<CalendarDataController, CalendarData>(CalendarDataController.new, retry: (_, _) => null);

class CalendarDataController extends AsyncNotifier<CalendarData> {
  CalendarRepository get _repo => ref.read(calendarRepositoryProvider);

  @override
  Future<CalendarData> build() async {
    final w = ref.watch(calendarWindowProvider);
    final repo = _repo;
    final results = await Future.wait([
      repo.appointments(from: w.from, to: w.to),
      repo.timeBlocks(from: w.from, to: w.to),
      repo.closures(),
      repo.staff(),
    ]);
    bool? google;
    try {
      google = await repo.googleConnected();
    } on AppError {
      google = null;
    }
    final staff = results[3] as List<CalStaff>;
    final names = {for (final s in staff) s.id: s.name};
    return CalendarData(
      appointments: results[0] as List<Appointment>,
      blocks: [for (final b in results[1] as List<TimeBlock>) _named(b, names)],
      closures: results[2] as List<Closure>,
      staff: staff,
      googleConnected: google,
    );
  }

  static TimeBlock _named(TimeBlock b, Map<String, String> names) =>
      TimeBlock(id: b.id, staffId: b.staffId, staffName: names[b.staffId], start: b.start, end: b.end, reason: b.reason, conflicts: b.conflicts);

  /// Reloads without blanking the screen; a failure keeps what is shown and marks it offline.
  Future<void> refresh() async {
    final previous = state.value;
    try {
      final w = ref.read(calendarWindowProvider);
      final repo = _repo;
      final appts = await repo.appointments(from: w.from, to: w.to);
      final blocks = await repo.timeBlocks(from: w.from, to: w.to);
      if (previous == null) return ref.invalidateSelf();
      final names = {for (final s in previous.staff) s.id: s.name};
      state = AsyncData(previous.copyWith(appointments: appts, blocks: [for (final b in blocks) _named(b, names)], offline: false));
    } on AppError catch (e) {
      if (previous == null) {
        state = AsyncError(e, StackTrace.current);
      } else {
        state = AsyncData(previous.copyWith(offline: true));
      }
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future.catchError((_) => const CalendarData(appointments: [], blocks: [], closures: [], staff: []));
  }

  void _replace(Appointment a) {
    ref.invalidate(relatedAppointmentsProvider);
    final cur = state.value;
    if (cur == null) return;
    final exists = cur.appointments.any((x) => x.id == a.id);
    state = AsyncData(cur.copyWith(appointments: exists ? [for (final x in cur.appointments) x.id == a.id ? a : x] : [...cur.appointments, a]));
  }

  // ── actions: each calls the server, then updates what is shown. Failures throw AppError for the caller to show. ──

  Future<Appointment> setStatus(Appointment a, ApptStatus s) async {
    final r = await _repo.setStatus(a.id, s);
    _replace(r);
    return r;
  }

  Future<Appointment> reschedule(Appointment a, DateTime start, {bool allowException = false, bool notifyCustomer = false}) async {
    final r = await _repo.reschedule(a.id, start, allowException: allowException, notifyCustomer: notifyCustomer);
    _replace(r);
    return r;
  }

  /// Changes the length, the prices or the description, by the server's keys.
  Future<Appointment> edit(Appointment a, Map<String, Object?> changes) async {
    final r = await _repo.edit(a.id, changes);
    _replace(r);
    return r;
  }

  Future<ArtistMove> moveToArtist(
    Appointment a, {
    required String staffId,
    DateTime? start,
    bool allowException = false,
    bool moveProject = false,
    bool notifyCustomer = false,
  }) async {
    final r = await _repo.moveToArtist(a.id, staffId: staffId, start: start, allowException: allowException, moveProject: moveProject, notifyCustomer: notifyCustomer);
    _replace(r.appointment);
    return r;
  }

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
  }) async {
    final r = await _repo.create(
      customerId: customerId,
      staffId: staffId,
      start: start,
      minutes: minutes,
      kind: kind,
      projectId: projectId,
      priceMin: priceMin,
      priceMax: priceMax,
      deposit: deposit,
      depositPaid: depositPaid,
      notes: notes,
      allowException: allowException,
    );
    _replace(r);
    return r;
  }

  Future<Appointment> closeSession(Appointment a, {int? finalPrice, required bool chargeWaived, PayMethod? method, int paidNow = 0}) async {
    final r = await _repo.closeSession(a.id, finalPrice: finalPrice, chargeWaived: chargeWaived, method: method, paidNow: paidNow);
    _replace(r);
    return r;
  }

  Future<void> retryGoogleSync(Appointment a) async {
    await _repo.retryGoogleSync(a.id);
    _replace(await _repo.appointment(a.id));
  }

  /// Every appointment whose sync failed is pushed again.
  Future<int> retryAllFailedSyncs() async {
    final failed = [for (final a in state.value?.appointments ?? const <Appointment>[]) if (a.sync == GoogleSync.pushFailed) a];
    for (final a in failed) {
      await retryGoogleSync(a);
    }
    return failed.length;
  }

  Future<TimeBlock> createBlock({required String staffId, required DateTime start, required DateTime end, String? reason}) async {
    final b = await _repo.createBlock(staffId: staffId, start: start, end: end, reason: reason);
    final cur = state.value;
    final named = _named(b, {for (final s in cur?.staff ?? const <CalStaff>[]) s.id: s.name});
    if (cur != null) state = AsyncData(cur.copyWith(blocks: [...cur.blocks, named]));
    return named;
  }

  Future<void> removeBlock(TimeBlock b) async {
    await _repo.removeBlock(b.id);
    final cur = state.value;
    if (cur != null) state = AsyncData(cur.copyWith(blocks: [for (final x in cur.blocks) if (x.id != b.id) x]));
  }
}

/// One appointment by id, as last loaded (null once it is gone).
final appointmentProvider = Provider.family<Appointment?, String>((ref, id) =>
    ref.watch(calendarDataProvider).value?.appointments.where((a) => a.id == id).firstOrNull);

/// An appointment fetched by id, for one the calendar has not loaded (the projects screen opens sessions from any date).
final fetchedAppointmentProvider = FutureProvider.autoDispose.family<Appointment, String>(
  (ref, id) => ref.read(calendarRepositoryProvider).appointment(id),
  retry: (_, _) => null,
);

/// The studio's artists, for a sheet opened where the calendar is not loaded (a project's panel).
final artistsProvider = FutureProvider.autoDispose<List<CalStaff>>((ref) => ref.read(calendarRepositoryProvider).staff(), retry: (_, _) => null);

/// One appointment by id wherever it is: as the calendar loaded it, else fetched. The sheets of an appointment read this,
/// so they open from a project, a customer or a link for an appointment of any month.
final anyAppointmentProvider = Provider.autoDispose.family<AsyncValue<Appointment>, String>((ref, id) {
  final loaded = ref.watch(appointmentProvider(id));
  return loaded != null ? AsyncData(loaded) : ref.watch(fetchedAppointmentProvider(id));
});

/// Whose appointments a record's page lists: a customer's, a project's, or an artist's from a day on.
typedef RelatedTo = ({String? customerId, String? projectId, String? staffId, DateTime? from});

/// The appointments of a customer, a project or an artist, newest first, whatever month the calendar shows.
final relatedAppointmentsProvider = FutureProvider.autoDispose.family<List<Appointment>, RelatedTo>(
  (ref, to) => ref.watch(calendarRepositoryProvider).related(customerId: to.customerId, projectId: to.projectId, staffId: to.staffId, from: to.from),
  retry: (_, _) => null,
);

/// Customers for the booking sheet's picker.
final calendarCustomersProvider = FutureProvider.family<List<CalCustomer>, String>((ref, q) => ref.read(calendarRepositoryProvider).customers(query: q.trim().isEmpty ? null : q.trim()));
