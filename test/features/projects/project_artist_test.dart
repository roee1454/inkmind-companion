import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/data/calendar_repository.dart';
import 'package:companion/features/calendar/logic/artist_move.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/features/projects/modals/project_artist_sheet.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'booking_flow_test.dart' show openProject;
import 'projects_support.dart';

/// Staff of the offline server.
const yuval = 'mock-staff-2', noam = 'mock-staff-4';

/// On a computer the artist is chosen from a dropdown.
Future<void> pickArtist(WidgetTester tester, String name) async {
  await tester.tap(find.text('בחרו מקעקע'));
  await settleProjects(tester);
  await tester.tap(find.text(name).last);
  await settleProjects(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('handing a project to another artist (offline server)', () {
    // p-8 (יובל) has one session ahead, pa-21, and sessions that already happened.
    test('the project and its open appointment go, what happened stays as it was', () async {
      final client = mockApiClient();
      final projects = ProjectsRepository(client.api);
      final calendar = CalendarRepository(client.api);
      final r = await projects.moveToArtist('p-8', staffId: noam);
      expect(r.appointments, 1);
      expect(r.told, CustomerTold.notAsked);
      expect((await projects.details('p-8')).primaryStaffId, noam);
      expect((await projects.board()).projects.firstWhere((p) => p.projectId == 'p-8').staffName, 'נועם דור');
      expect((await calendar.appointment('pa-21')).staffId, noam);
      expect((await calendar.appointment('pa-20')).staffId, yuval, reason: 'a session that took place');
    });

    test('without its appointments only the project goes', () async {
      final client = mockApiClient();
      final projects = ProjectsRepository(client.api);
      final r = await projects.moveToArtist('p-8', staffId: noam, moveAppointments: false);
      expect(r.appointments, 0);
      expect((await projects.details('p-8')).primaryStaffId, noam);
      expect((await CalendarRepository(client.api).appointment('pa-21')).staffId, yuval);
    });

    test('all or none: one appointment the artist cannot take stops the whole move, unless staff allow an exception', () async {
      final client = mockApiClient();
      final projects = ProjectsRepository(client.api);
      final calendar = CalendarRepository(client.api);
      final session = await calendar.appointment('pa-21');
      await calendar.create(customerId: 'cust-2', staffId: noam, start: session.start, minutes: 60, kind: ApptKind.session, allowException: true);
      late AppError e;
      try {
        await projects.moveToArtist('p-8', staffId: noam);
      } on AppError catch (x) {
        e = x;
      }
      expect(e.code, 'artist_not_available');
      expect((await projects.details('p-8')).primaryStaffId, yuval);
      expect((await calendar.appointment('pa-21')).staffId, yuval);

      final r = await projects.moveToArtist('p-8', staffId: noam, allowException: true);
      expect(r.appointments, 1);
      final moved = await calendar.appointment('pa-21');
      expect(moved.staffId, noam);
      expect(moved.isException, isTrue);
    });
  });

  testWidgets('from the project\'s menu: pick an artist, and the panel names them', (tester) async {
    final r = await openProject(tester, 'p-8');
    await tester.tap(find.bySemanticsLabel('פעולות'));
    await settleProjects(tester);
    await tester.tap(find.text('העברה למקעקע אחר'));
    await settleProjects(tester);
    expect(find.byType(ProjectArtistSheet), findsOneWidget);
    expect(find.textContaining('כרגע אצל יובל אברהם'), findsOneWidget);
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'העברה')).onPressed, isNull, reason: 'nobody chosen yet');
    expect(
      tester.widget<AppDropdown<String>>(find.byType(AppDropdown<String>).last).options,
      allOf(contains(('נועם דור', noam)), isNot(contains(('יובל אברהם', yuval)))),
      reason: 'the artist it has is not offered',
    );

    await pickArtist(tester, 'נועם דור');
    await settleProjects(tester);
    expect(find.text('להעביר גם את התור הפתוח'), findsOneWidget, reason: 'one session is still ahead');
    expect(find.text('לעדכן את הלקוח'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'העברה לנועם'));
    await settleProjects(tester);
    expect(find.byType(ProjectArtistSheet), findsNothing);
    expect(find.text('הפרויקט והתור הפתוח שלו הועברו לנועם, והלקוח עודכן'), findsOneWidget, reason: 'the switch is on unless staff turn it off');
    expect((await r.container.read(projectDetailProvider('p-8').future)).primaryStaffId, noam);
    expect(find.text('נועם דור'), findsWidgets, reason: 'the summary names the new artist');
    // The toast's timer.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('an artist who is busy for the open session: the sheet says so and moves it only as an exception', (tester) async {
    final server = mockApiClient();
    final calendar = CalendarRepository(server.api);
    // Before the first pump: what the offline server loads on the real clock can be read on the test's, not the other way round.
    await tester.runAsync(() async {
      final session = await calendar.appointment('pa-21');
      await calendar.create(customerId: 'cust-2', staffId: noam, start: session.start, minutes: 60, kind: ApptKind.session, allowException: true);
    });
    final r = await openProject(tester, 'p-8', server: server);
    await tester.tap(find.bySemanticsLabel('פעולות'));
    await settleProjects(tester);
    await tester.tap(find.text('העברה למקעקע אחר'));
    await settleProjects(tester);
    await pickArtist(tester, 'נועם דור');
    await settleProjects(tester);
    await tester.tap(find.widgetWithText(AppButton, 'העברה לנועם'));
    await settleProjects(tester);

    expect(find.byType(ProjectArtistSheet), findsOneWidget, reason: 'nothing moved');
    expect(find.textContaining('אפשר להעביר בכל זאת כחריגה'), findsOneWidget);
    final button = find.widgetWithText(AppButton, 'העברה לנועם כחריגה');
    expect(tester.widget<AppButton>(button).onPressed, isNull, reason: 'until staff allow the exception');

    await tester.tap(find.bySemanticsLabel('לאשר חריגה').last);
    await settleProjects(tester);
    await tester.tap(button);
    await settleProjects(tester);
    expect(find.byType(ProjectArtistSheet), findsNothing);
    expect(find.text('הפרויקט והתור הפתוח שלו הועברו לנועם, והלקוח עודכן'), findsOneWidget, reason: 'the switch is on unless staff turn it off');
    expect((await r.container.read(projectDetailProvider('p-8').future)).primaryStaffId, noam);
    // The toast's timer.
    await tester.pump(const Duration(seconds: 5));
  });
}
