import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/routing/app_links.dart';
import 'package:companion/features/calendar/modals/artist_move_sheet.dart';
import 'package:companion/features/calendar/modals/calendar_sheet_frame.dart';
import 'package:companion/features/calendar/modals/calendar_sheets.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../projects/projects_support.dart';

/// An appointment opens from anywhere (a project, a customer, a link), whatever month it is in: the calendar holds only
/// the weeks around the month it shows.
void main() {
  /// A page with one button that opens the appointment, over the offline server. Returns the id of a session of
  /// project p-1 that is older than the weeks the calendar has loaded.
  Future<({ProviderContainer container, String id})> pumpOpener(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await warmUp(tester);
    final client = mockApiClient();
    final container = ProviderContainer(overrides: [apiClientProvider.overrideWithValue(client)]);
    addTearDown(container.dispose);
    final detail = (await tester.runAsync(() => ProjectsRepository(client.api).details('p-1')))!;
    final window = container.read(calendarWindowProvider);
    final old = detail.timeline.where((a) => a.start.isBefore(window.from)).toList();
    expect(old, isNotEmpty, reason: 'the sample project has sessions from months ago');
    final id = old.first.id;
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
    return (container: container, id: id);
  }

  testWidgets('the details of an appointment the calendar has not loaded are fetched and shown', (tester) async {
    final r = await pumpOpener(tester);
    expect(r.container.read(appointmentProvider(r.id)), isNull, reason: 'outside the loaded weeks');
    await tester.tap(find.text('פתיחה'));
    await settleProjects(tester);
    expect(find.byType(AppointmentDetailsSheet), findsOneWidget);
    expect(find.text('התור לא נמצא.'), findsNothing);
    expect(find.text('פרטי התור'), findsOneWidget);
    expect(find.text('דנה לוי'), findsWidgets, reason: 'the customer of project p-1');
    for (final link in ['כרטיס הלקוח', 'הצגה ביומן']) {
      expect(find.text(link), findsOneWidget, reason: link);
    }
  });

  testWidgets('the sheets opened from the details find the same appointment', (tester) async {
    await pumpOpener(tester);
    await tester.tap(find.text('פתיחה'));
    await settleProjects(tester);
    await tester.ensureVisible(find.text('שינוי סטטוס'));
    await tester.pump();
    await tester.tap(find.text('שינוי סטטוס'));
    await settleProjects(tester);
    expect(find.byType(ChangeStatusSheet), findsOneWidget);
    expect(find.text('התור לא נמצא.'), findsNothing);
  });

  testWidgets('the sheet that hands it to another artist finds it too', (tester) async {
    final r = await pumpOpener(tester);
    showCalSheet<void>(tester.element(find.text('פתיחה')), MoveToArtistSheet(id: r.id));
    await settleProjects(tester);
    expect(find.text('התור לא נמצא.'), findsNothing);
    expect(find.text('כרגע אצל'), findsOneWidget);
    expect(find.text('דנה לוי'), findsWidgets);
  });

  testWidgets('an appointment that does not exist says so instead of loading forever', (tester) async {
    await pumpOpener(tester);
    final context = tester.element(find.text('פתיחה'));
    AppLinks.appointment(context, 'no-such-appointment');
    await settleProjects(tester);
    expect(find.text('התור לא נמצא.'), findsOneWidget);
  });
}
