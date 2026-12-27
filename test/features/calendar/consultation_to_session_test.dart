import 'dart:async';

import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/routing/app_links.dart';
import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/modals/calendar_sheets.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/projects/logic/booking_logic.dart';
import 'package:companion/features/projects/modals/project_booking_sheet.dart';
import 'package:companion/features/projects/modals/project_estimate_sheet.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../projects/projects_support.dart';

/// From a consultation's details straight to booking the first session of the tattoo, in the same project.
void main() {
  const book = 'קביעת סשן ראשון';

  Future<ProviderContainer> open(WidgetTester tester, String id, {Size size = const Size(390, 844), List<Override> overrides = const []}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await warmUp(tester);
    final client = mockApiClient();
    final container = ProviderContainer(overrides: [apiClientProvider.overrideWithValue(client), ...overrides]);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('he'),
          supportedLocales: const [Locale('he')],
          localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          home: Scaffold(body: Builder(builder: (context) => AppButton(label: 'פתיחה', onPressed: () => AppLinks.appointment(context, id)))),
        ),
      ),
    );
    await settleProjects(tester);
    await tester.tap(find.text('פתיחה'));
    await settleProjects(tester);
    expect(find.byType(AppointmentDetailsSheet), findsOneWidget);
    return container;
  }

  for (final (name, size) in [('a phone', const Size(390, 844)), ('a computer', const Size(1440, 1200))]) {
    testWidgets('a consultation that is over offers the first session beside the estimate, on $name', (tester) async {
      final container = await open(tester, 'pa-27', size: size);
      await tester.tap(find.widgetWithText(AppButton, book));
      await settleProjects(tester);
      expect(find.byType(ProjectBookingSheet), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, book).last);
      await settleProjects(tester);
      expect(find.byType(ProjectBookingSheet), findsNothing);
      final detail = await container.read(projectDetailProvider('p-13').future);
      expect(detail.timeline.map((a) => a.kind), containsAll(['consultation', 'session']), reason: 'the same project');
      expect(find.widgetWithText(AppButton, book), findsNothing, reason: 'booked: nothing left to offer');
    });
  }

  testWidgets('the estimate is the main button, and the first session once it was sent', (tester) async {
    final container = await open(tester, 'pa-27');
    expect(find.text('פתיחת שיחה עם הלקוח'), findsOneWidget, reason: 'the conversation is among the links');
    await tester.tap(find.widgetWithText(AppButton, 'שליחת הערכה'));
    await settleProjects(tester);
    expect(find.byType(ProjectEstimateSheet), findsOneWidget);
    unawaited(container.read(projectActionsProvider).sendEstimate('p-13', (priceMin: 800, priceMax: 1200, durationMinutes: 180, sessions: 1, deposit: 200)));
    await settleProjects(tester);
    Navigator.of(tester.element(find.byType(ProjectEstimateSheet))).pop();
    await settleProjects(tester);
    expect(find.widgetWithText(AppButton, 'שליחת הערכה'), findsNothing);
    expect(find.widgetWithText(AppButton, book), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'פתיחת שיחה'), findsOneWidget);
    expect(find.text('שליחת הערכה חדשה'), findsOneWidget, reason: 'another one can still go out');
  });

  testWidgets('with no conversation there is nowhere to send an estimate', (tester) async {
    final silent = Appointment(
      id: 'pa-27',
      projectId: 'p-13',
      customerId: 'cust-8',
      chatId: null,
      staffId: 'mock-staff-2',
      staffName: 'יובל אברהם',
      clientName: 'יעל שמש',
      clientPhone: null,
      start: DateTime(2026, 12, 20, 13),
      minutes: 30,
      kind: ApptKind.consultation,
      status: ApptStatus.completed,
    );
    await open(tester, 'pa-27', overrides: [anyAppointmentProvider('pa-27').overrideWithValue(AsyncData(silent))]);
    expect(find.widgetWithText(AppButton, book), findsOneWidget);
    expect(find.textContaining('שליחת הערכה'), findsNothing);
  });

  testWidgets('a consultation still ahead has it among its links, and the times start after it', (tester) async {
    final container = await open(tester, 'pa-25');
    expect(find.widgetWithText(AppButton, book), findsNothing, reason: 'the main button is still about the consultation');
    await tester.ensureVisible(find.text(book));
    await tester.pump();
    await tester.tap(find.text(book));
    await settleProjects(tester);
    expect(find.byType(ProjectBookingSheet), findsOneWidget);
    final detail = await container.read(projectDetailProvider('p-11').future);
    final consultation = detail.timeline.singleWhere((a) => a.kind == 'consultation').start;
    final from = suggestFrom(detail, container.read(calendarClockProvider)());
    expect(from, DateTime(consultation.year, consultation.month, consultation.day + 1));
  });

  testWidgets('it is not offered once the project has a session', (tester) async {
    await open(tester, 'pa-23');
    expect(find.text(book), findsNothing);
    expect(find.widgetWithText(AppButton, 'פתיחת שיחה'), findsOneWidget);
  });

  testWidgets('it is not offered in a lost project', (tester) async {
    await open(tester, 'pa-26');
    expect(find.text(book), findsNothing);
  });

  testWidgets('a session has no such link', (tester) async {
    await open(tester, 'pa-24');
    expect(find.text(book), findsNothing);
  });
}
