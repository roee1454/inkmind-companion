import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/features/onboarding/data/onboarding_repository.dart';
import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/logic/calendar_filter.dart';
import 'package:companion/features/calendar/logic/calendar_format.dart';
import 'package:companion/features/calendar/screens/calendar_screen.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/calendar/widgets/calendar_desk_bar.dart';
import 'package:companion/features/calendar/widgets/calendar_week_grid.dart';
import 'package:companion/features/calendar/widgets/calendar_widgets.dart' show CalDayStrip, CalNavButton, CalWeekDayLine;
import 'package:companion/ui/app_month_grid.dart';
import 'package:companion/ui/app_time_grid.dart';
import 'package:companion/ui/app_week_board.dart';
import 'package:companion/features/projects/state/projects_state.dart' show projectBoardProvider;
import 'package:companion/ui/app_icons.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

/// The mock API's "today" is the real one, so the tests read it from the same clock.
ProviderContainer container() {
  final client = ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(latency: Duration.zero),
  );
  return ProviderContainer(overrides: [
    apiClientProvider.overrideWithValue(client),
    authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
    tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
    onboardingRepositoryProvider.overrideWithValue(FakeOnboardingRepository()),
  ]);
}

Future<void> pumpCalendar(WidgetTester tester, ProviderContainer c) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(c.dispose);
  // The mock reads assets and waits on real timers: load it outside the test's fake clock.
  await tester.runAsync(() => c.read(calendarDataProvider.future));
  // The tiles name each appointment's project from the projects board, which the app already holds.
  await tester.runAsync(() => c.read(projectBoardProvider.future));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        theme: AppTheme.light,
        home: const CalendarScreen(),
      ),
    ),
  );
  await settle(tester);
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a numeric range is isolated so an RTL paragraph keeps its order', () {
    expect(ltrRange('09:30 – 10:00'), '\u2066' '09:30 – 10:00' '\u2069');
    expect(weekStart(DateTime(2026, 12, 11)), DateTime(2026, 12, 6));
  });

  test('manual transitions follow the server rules', () {
    expect(ApptStatus.completed.manualTargets, isNot(contains(ApptStatus.cancelled)));
    expect(ApptStatus.cancelled.manualTargets, [ApptStatus.pending, ApptStatus.confirmed]);
  });

  testWidgets('renders the top bar (views and actions, no title), and a day of appointments', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    for (final v in ['חודש', 'שבוע', 'יום']) {
      expect(find.text(v), findsWidgets, reason: v);
    }
    expect(find.bySemanticsLabel('הוספה'), findsOneWidget);
    // One plus opens a menu with both actions, each labeled.
    await tester.tap(find.bySemanticsLabel('הוספה'));
    await tester.pumpAndSettle();
    expect(find.text('תור חדש'), findsOneWidget);
    expect(find.text('חסימת זמן'), findsOneWidget);
    // Closed with the key: a tap on the page also reaches the day under the menu, and at some hours an appointment is there.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('חסימת זמן'), findsNothing);
    // The artist filter moved into the header: an icon that opens the filter sheet.
    expect(find.text('כל האמנים'), findsNothing);
    expect(find.bySemanticsLabel('סינון'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('חודש').first)), TextDirection.rtl);
    // The views are at the start (right) and the actions at the end (left).
    expect(tester.getCenter(find.text('חודש').first).dx, greaterThan(tester.getCenter(find.bySemanticsLabel('הוספה')).dx));
  });

  testWidgets('the filter icon opens a sheet of accordions that narrows the calendar', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    await tester.tap(find.bySemanticsLabel('סינון'));
    await tester.pumpAndSettle();
    for (final t in ['אמן', 'סטטוס', 'מחיר', 'פרויקט']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    // Closed rows say "הכל"; opening status shows its chips and picking one filters.
    await tester.tap(find.text('סטטוס'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('בוטל'));
    await tester.pumpAndSettle();
    expect(c.read(calendarFiltersProvider).statuses, {ApptStatus.cancelled});
    // Clearing resets everything.
    await tester.tap(find.text('ניקוי כל הסינונים'));
    await tester.pumpAndSettle();
    expect(c.read(calendarFiltersProvider).active, isFalse);
  });

  test('filters keep only the appointments that match every chosen group', () {
    Appointment a(String id, ApptStatus st, {int? price, String? project}) => Appointment(
      id: id, customerId: 'c', staffId: 's', staffName: 'ס', clientName: 'ל', clientPhone: null,
      start: DateTime(2026, 12, 17, 10), minutes: 60, kind: ApptKind.session, status: st, finalPrice: price, projectId: project);
    final data = CalendarData(
      appointments: [a('1', ApptStatus.confirmed, price: 400, project: 'p1'), a('2', ApptStatus.pending, price: 2000, project: 'p2'), a('3', ApptStatus.pending)],
      blocks: const [], closures: const [], staff: const []);
    List<String> ids(CalendarFilters f) => [for (final x in f.apply(data).appointments) x.id];
    expect(ids(const CalendarFilters()), ['1', '2', '3']);
    expect(ids(const CalendarFilters(statuses: {ApptStatus.pending})), ['2', '3']);
    expect(ids(const CalendarFilters(prices: {PriceBand.upTo500, PriceBand.none})), ['1', '3']);
    expect(ids(const CalendarFilters(projectIds: {'p2'})), ['2']);
    expect(ids(const CalendarFilters(statuses: {ApptStatus.pending}, prices: {PriceBand.from1500})), ['2']);
  });

  testWidgets('previous is on the right and points right, next is on the left and points left, in every view', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    for (final view in ['חודש', 'שבוע', 'יום']) {
      await tester.tap(find.text(view));
      await settle(tester);
      Finder nav(String label) => find.byWidgetPredicate((w) => w is CalNavButton && w.label == label);
      final prev = tester.widget<CalNavButton>(nav('הקודם'));
      final next = tester.widget<CalNavButton>(nav('הבא'));
      expect(tester.getCenter(nav('הקודם')).dx, greaterThan(tester.getCenter(nav('הבא')).dx), reason: '$view: previous sits on the right');
      // Both icons mirror in right-to-left, so "back" is drawn pointing right and "forward" pointing left.
      expect(prev.icon, AppIcons.back, reason: '$view: previous');
      expect(next.icon, AppIcons.forward, reason: '$view: next');
      expect(prev.icon.mirrorsInRtl && next.icon.mirrorsInRtl, isTrue, reason: 'the chevrons mirror with the text');
    }
  });

  testWidgets('on a computer the week has a row per artist with the open appointments; a phone keeps the list', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    c.read(calendarFocusProvider.notifier).setView(CalendarView.week);
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(find.byType(CalWeekBoard), findsOneWidget);
    final board = tester.widget<WeekBoard>(find.byType(WeekBoard));
    final data = c.read(calendarDataProvider).value!;
    expect(board.days, hasLength(7));
    expect(board.days.last.closedLabel, isNotNull, reason: 'Saturday is closed');
    expect(board.rows.take(data.staff.length).map((r) => r.name), data.staff.map((s) => s.firstName));
    final start = weekStart(c.read(calendarFocusProvider).day);
    final open = [for (var i = 0; i < 7; i++) ...data.appointmentsOn(addDays(start, i)).where(CalWeekGrid.shown)];
    expect(board.rows.expand((r) => r.cells).expand((cell) => cell.events.where((e) => !e.blocked)), hasLength(open.length));

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.byType(CalWeekBoard), findsNothing);
  });

  testWidgets('on a computer choosing an artist over the calendar turns the week into their hours, and "כולם" back', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    c.read(calendarFocusProvider.notifier).setView(CalendarView.week);
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    final data = c.read(calendarDataProvider).value!;
    final artist = data.staff.last;
    Finder option(String name) => find.descendant(of: find.byType(CalDeskBar), matching: find.text(name));
    await tester.tap(option(artist.firstName));
    await tester.pumpAndSettle();
    expect(c.read(calendarFocusProvider).staffId, artist.id);
    final grid = tester.widget<TimeGrid>(find.byType(TimeGrid));
    expect(grid.columns, hasLength(7));
    final start = weekStart(c.read(calendarFocusProvider).day);
    final own = [for (var i = 0; i < 7; i++) ...data.appointmentsOn(addDays(start, i), staffId: artist.id).where(CalWeekGrid.shown)];
    expect(grid.columns.expand((col) => col.events.where((e) => !e.blocked)), hasLength(own.length));

    await tester.tap(option('כולם'));
    await tester.pumpAndSettle();
    expect(find.byType(CalWeekBoard), findsOneWidget);
  });

  testWidgets('on a computer the filter has no artist, counts what the grid shows, and clearing it keeps the artist', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    final data = c.read(calendarDataProvider).value!;
    // In the month on show, or the calendar loads another.
    final month = c.read(calendarFocusProvider).month;
    final artist = data.staff.first.id;
    bool here(Appointment a) => a.status == ApptStatus.cancelled && a.staffId == artist && a.day.year == month.year && a.day.month == month.month;
    c.read(calendarFocusProvider.notifier)
      ..setView(CalendarView.month)
      ..setArtist(artist);
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    int drawn() => tester.widget<MonthGrid>(find.byType(MonthGrid)).days.where((d) => d.inMonth).expand((d) => d.events).where((e) => !e.blocked).length;
    String count(int n) => n == 1 ? 'הצגת תור אחד' : 'הצגת $n תורים';

    await tester.tap(find.text('סינון'));
    await tester.pumpAndSettle();
    expect(find.text('אמן'), findsNothing);
    expect(find.text(count(drawn())), findsOneWidget);
    await tester.tap(find.text('בוטל'));
    await tester.pumpAndSettle();
    final cancelled = data.appointments.where(here).length;
    expect(drawn(), cancelled, reason: 'the filter asks for them, so they show');
    expect(find.text(count(cancelled)), findsOneWidget);
    await tester.tap(find.text('ניקוי כל הסינונים'));
    await tester.pumpAndSettle();
    expect(c.read(calendarFiltersProvider).active, isFalse);
    expect(c.read(calendarFocusProvider).staffId, artist);
  });

  testWidgets('on a computer a day is an hour grid with a column per artist', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    final data = c.read(calendarDataProvider).value!;
    // A working day with appointments, so the columns have something in them.
    final day = data.appointments.where((a) => a.isOpen && !isSaturday(a.day) && data.closureOn(a.day) == null).first.day;
    c.read(calendarFocusProvider.notifier).openDay(day);
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(find.byType(CalDayGrid), findsOneWidget);
    final grid = tester.widget<TimeGrid>(find.byType(TimeGrid));
    final unassigned = data.appointmentsOn(day).any((a) => a.staffId == null && CalWeekGrid.shown(a));
    expect(grid.columns, hasLength(data.staff.length + (unassigned ? 1 : 0)));
    expect(grid.columns.first.title, data.staff.first.firstName);
    final shown = data.appointmentsOn(day).where(CalWeekGrid.shown).length;
    expect(grid.columns.expand((col) => col.events.where((e) => !e.blocked)), hasLength(shown));
  });

  testWidgets('switches between month, week and day', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    await tester.tap(find.text('שבוע'));
    await settle(tester);
    expect(c.read(calendarFocusProvider).view, CalendarView.week);
    expect(find.byType(CalWeekDayLine), findsWidgets);
    await tester.tap(find.text('חודש'));
    await settle(tester);
    expect(c.read(calendarFocusProvider).view, CalendarView.month);
    await tester.tap(find.text('יום'));
    await settle(tester);
    expect(c.read(calendarFocusProvider).view, CalendarView.day);
  });

  testWidgets('the tabs read from the right: day, week, month', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    double x(String label) => tester.getCenter(find.text(label)).dx;
    expect(x('יום'), greaterThan(x('שבוע')));
    expect(x('שבוע'), greaterThan(x('חודש')));
  });

  testWidgets('the week on a phone is its seven days one under the other, with no strip of days over them', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    expect(find.byType(CalDayStrip), findsOneWidget, reason: 'the day keeps it');
    final focus = c.read(calendarFocusProvider);
    // Days of the month that is loaded: a Sunday to Saturday inside it, an appointment on its Sunday, a closure on its Tuesday.
    final sunday = weekStart(DateTime(focus.month.year, focus.month.month, 14));
    final appt = Appointment(
      id: 'a', customerId: 'c', staffId: null, staffName: null, clientName: 'דנה', clientPhone: null,
      start: sunday.add(const Duration(hours: 10)), minutes: 60, kind: ApptKind.session, status: ApptStatus.confirmed);
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    c.read(calendarDataProvider.notifier).state = AsyncData(
      c.read(calendarDataProvider).value!.copyWith(appointments: [appt], blocks: const [], closures: [Closure(id: 'x', day: addDays(sunday, 2), reason: 'חנוכה')]),
    );
    c.read(calendarFocusProvider.notifier)
      ..pick(sunday)
      ..setView(CalendarView.week);
    await settle(tester);
    expect(find.byType(CalDayStrip), findsNothing);
    final lines = tester.widgetList<CalWeekDayLine>(find.byType(CalWeekDayLine)).toList();
    expect([for (final l in lines) l.day], [for (var i = 0; i < 7; i++) addDays(sunday, i)]);
    expect([for (final l in lines) l.note], [null, 'אין תורים', 'סגור · חנוכה', 'אין תורים', 'אין תורים', 'אין תורים', 'סגור']);

    // Both hours of the card end at the same right edge, before the name.
    expect(tester.getTopRight(find.text('10:00')).dx, tester.getTopRight(find.text('11:00')).dx);
    expect(tester.getTopRight(find.text('דנה')).dx, lessThan(tester.getTopLeft(find.text('10:00')).dx));

    await tester.tap(find.text('שני'));
    await settle(tester);
    expect(c.read(calendarFocusProvider).view, CalendarView.day);
    expect(c.read(calendarFocusProvider).day, addDays(sunday, 1));
  });

  testWidgets('opens the appointment details sheet and confirms a pending one', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    final data = c.read(calendarDataProvider).value!;
    final pending = data.appointments.firstWhere((a) => a.status == ApptStatus.pending && data.appointmentsOn(a.day).where((o) => o.clientName == a.clientName).length == 1);
    c.read(calendarFocusProvider.notifier).openDay(pending.day);
    await settle(tester);
    // The day grid scrolls sideways when the artists do not fit: the pending one's column can start offscreen.
    await tester.ensureVisible(find.text(pending.clientName, skipOffstage: false).first);
    await settle(tester);
    await tester.tap(find.text(pending.clientName).first);
    await settle(tester);
    expect(find.text('פרטי התור'), findsOneWidget);
    expect(find.text('אישור התור'), findsOneWidget);
    await tester.tap(find.text('אישור התור'));
    // The mock reads its files on real timers and answers on the fake clock: alternate.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(c.read(appointmentProvider(pending.id))!.status, ApptStatus.confirmed);
  });
}
