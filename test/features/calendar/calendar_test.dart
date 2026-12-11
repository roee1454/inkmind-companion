import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/features/onboarding/data/onboarding_repository.dart';
import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/logic/calendar_format.dart';
import 'package:companion/features/calendar/screens/calendar_screen.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  testWidgets('renders the header, views and a day of appointments', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    expect(find.text('יומן'), findsWidgets);
    expect(find.text('חסימת זמן'), findsOneWidget);
    expect(find.text('תור חדש'), findsOneWidget);
    expect(find.text('כל האמנים'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('יומן').first)), TextDirection.rtl);
    final title = tester.getCenter(find.text('חסימת זמן'));
    final newBtn = tester.getCenter(find.text('תור חדש'));
    expect(title.dx, lessThan(newBtn.dx + 200));
  });

  testWidgets('switches between month, week and day', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    await tester.tap(find.text('שבוע'));
    await settle(tester);
    expect(c.read(calendarFocusProvider).view, CalendarView.week);
    expect(find.textContaining('· '), findsWidgets);
    await tester.tap(find.text('חודש'));
    await settle(tester);
    expect(find.text('ממתין לאישור'), findsOneWidget, reason: 'the legend');
    await tester.tap(find.text('יום'));
    await settle(tester);
    expect(c.read(calendarFocusProvider).view, CalendarView.day);
  });

  testWidgets('opens the appointment details sheet and confirms a pending one', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    final data = c.read(calendarDataProvider).value!;
    final pending = data.appointments.firstWhere((a) => a.status == ApptStatus.pending && data.appointmentsOn(a.day).where((o) => o.clientName == a.clientName).length == 1);
    c.read(calendarFocusProvider.notifier).openDay(pending.day);
    await settle(tester);
    await tester.ensureVisible(find.text(pending.clientName).first);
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
