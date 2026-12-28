import 'dart:convert' show jsonDecode;

import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/data/calendar_repository.dart';
import 'package:companion/features/calendar/logic/artist_move.dart';
import 'package:companion/features/calendar/logic/calendar_slots.dart';
import 'package:companion/features/calendar/modals/artist_move_sheet.dart';
import 'package:companion/features/calendar/modals/calendar_sheets.dart' show RescheduleSheet;
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:dio/dio.dart' show InterceptorsWrapper;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../projects/projects_support.dart';
import 'calendar_test.dart' show container, pumpCalendar, settle;

/// Staff of the offline server.
const michal = 'mock-staff-3', roee = 'mock-staff-owner';

Future<AppError> failure(Future<void> Function() call) async {
  try {
    await call();
  } on AppError catch (e) {
    return e;
  }
  throw StateError('expected the call to fail');
}

AppSwitch tellSwitch(WidgetTester tester) =>
    tester.widget<AppSwitch>(find.byWidgetPredicate((w) => w is AppSwitch && w.semanticLabel == 'לעדכן את הלקוח'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('what staff read after the move', () {
    test('says whether the customer heard, and why not', () {
      expect(movedMessage('התור הועבר למאיה', CustomerTold.notAsked), 'התור הועבר למאיה');
      expect(movedMessage('התור הועבר למאיה', CustomerTold.sent), 'התור הועבר למאיה, והלקוח עודכן');
      expect(movedMessage('התור הועבר למאיה', CustomerTold.windowClosed), contains('24 שעות'));
      expect(movedMessage('התור הועבר למאיה', CustomerTold.noConversation), contains('אין לו שיחה'));
      expect(movedMessage('התור הועבר למאיה', CustomerTold.blocked), contains('חסום'));
      expect(movedMessage('התור הועבר למאיה', CustomerTold.failed), contains('לא נשלחה'));
    });

    test('only an answer staff asked for and did not get is a miss', () {
      expect([for (final t in CustomerTold.values) if (t.missed) t], [CustomerTold.windowClosed, CustomerTold.noConversation, CustomerTold.blocked, CustomerTold.failed]);
      expect(CustomerTold.parse('window_closed'), CustomerTold.windowClosed);
      expect(CustomerTold.parse('something_new'), CustomerTold.failed, reason: 'a newer server: staff check with the customer');
    });
  });

  group('handing an appointment to another artist (offline server)', () {
    // pa-24 is the session of project p-10 (מיכל), a day ahead; the owner has nothing then.
    test('moves it, with the artist\'s name, and leaves the project where it was', () async {
      final client = mockApiClient();
      final calendar = CalendarRepository(client.api);
      final r = await calendar.moveToArtist('pa-24', staffId: roee);
      expect(r.appointment.staffId, roee);
      expect(r.appointment.staffName, 'רואי חיילי');
      expect(r.projectMoved, isFalse);
      expect(r.told, CustomerTold.notAsked);
      expect((await calendar.appointment('pa-24')).staffId, roee);
      expect((await ProjectsRepository(client.api).details('p-10')).primaryStaffId, michal);
    });

    test('with the project: the board names the new artist', () async {
      final client = mockApiClient();
      final projects = ProjectsRepository(client.api);
      final r = await CalendarRepository(client.api).moveToArtist('pa-24', staffId: roee, moveProject: true);
      expect(r.projectMoved, isTrue);
      expect((await projects.details('p-10')).primaryStaffId, roee);
      expect((await projects.board()).projects.firstWhere((p) => p.projectId == 'p-10').staffName, 'רואי חיילי');
    });

    test('a new time goes in the same step', () async {
      final calendar = CalendarRepository(mockApiClient().api);
      final before = await calendar.appointment('pa-24');
      final later = before.start.add(const Duration(days: 2));
      final r = await calendar.moveToArtist('pa-24', staffId: roee, start: later);
      expect(r.appointment.start, later);
      expect(r.appointment.staffId, roee);
    });

    test('an artist who is busy then is refused, and an exception moves it anyway', () async {
      final calendar = CalendarRepository(mockApiClient().api);
      final a = await calendar.appointment('pa-24');
      await calendar.create(customerId: 'cust-2', staffId: roee, start: a.start, minutes: 60, kind: ApptKind.session, allowException: true);
      final e = await failure(() => calendar.moveToArtist('pa-24', staffId: roee));
      expect(e.code, 'artist_not_available');
      expect(e.status, 409);
      expect((await calendar.appointment('pa-24')).staffId, michal, reason: 'nothing moved');

      final r = await calendar.moveToArtist('pa-24', staffId: roee, allowException: true);
      expect(r.appointment.staffId, roee);
      expect(r.appointment.isException, isTrue);
    });

    test('the artist it already has is refused, and a customer with no conversation is not told', () async {
      final calendar = CalendarRepository(mockApiClient().api);
      expect((await failure(() => calendar.moveToArtist('pa-24', staffId: michal))).code, 'artist_unchanged');
      // An appointment that did not come from a conversation.
      final r = await calendar.moveToArtist('ap-12', staffId: roee, allowException: true, notifyCustomer: true);
      expect(r.told, CustomerTold.noConversation);
    });
  });

  group('the sheet', () {
    testWidgets('from the appointment\'s details: pick an artist, and it is theirs', (tester) async {
      final c = container();
      await pumpCalendar(tester, c);
      final data = c.read(calendarDataProvider).value!;
      final now = DateTime.now();
      // An open appointment still ahead whose customer shows once that day, and an artist who is free for it.
      late CalStaff to;
      final a = data.appointments.firstWhere((a) {
        // (One with a deposit is left out: its badge is too wide in the test font.)
        if (!a.isOpen || !a.start.isAfter(now) || a.staffId == null || a.deposit != null) return false;
        if (data.appointmentsOn(a.day).where((o) => o.clientName == a.clientName).length != 1) return false;
        final free = data.staff.where((s) => s.id != a.staffId && conflictReason(data, a.day, s.id, a.startMinutes, a.minutes, ignoreId: a.id) == null);
        if (free.isEmpty) return false;
        to = free.first;
        return true;
      });
      c.read(calendarFocusProvider.notifier).openDay(a.day);
      await settle(tester);
      // The day is a lazy list: on a full day the row is not built until it is scrolled to.
      await tester.scrollUntilVisible(find.text(a.clientName), 200, scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first);
      await tester.ensureVisible(find.text(a.clientName, skipOffstage: false).first);
      await settle(tester);
      await tester.tap(find.text(a.clientName).first);
      await settle(tester);
      expect(find.text('מקעקע/ת'), findsOneWidget, reason: 'the details name the artist');

      await tester.ensureVisible(find.text('העברה למקעקע אחר'));
      await settle(tester);
      await tester.tap(find.text('העברה למקעקע אחר'));
      await settle(tester);
      expect(find.byType(MoveToArtistSheet), findsOneWidget);
      expect(find.text('כרגע אצל'), findsOneWidget);
      expect(tester.widget<AppButton>(find.widgetWithText(AppButton, 'העברה')).onPressed, isNull, reason: 'nobody chosen yet');

      await tester.tap(find.text('בחירת מקעקע/ת'));
      await settle(tester);
      await tester.tap(find.text(to.name).last);
      await settle(tester);
      // Telling the customer is a switch, on until staff turn it off, where there is a conversation to tell them in.
      expect(tellSwitch(tester).value, a.chatId != null);
      expect(find.text('לשנות גם את המועד'), findsOneWidget);

      await tester.ensureVisible(find.widgetWithText(AppButton, 'העברה ל${to.firstName}'));
      await tester.tap(find.widgetWithText(AppButton, 'העברה ל${to.firstName}'));
      // The mock reads its files on real timers and answers on the fake clock: alternate.
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(c.read(appointmentProvider(a.id))!.staffId, to.id);
      await settle(tester);
      expect(find.byType(MoveToArtistSheet), findsNothing, reason: 'the sheet closed');
      expect(find.text('התור הועבר ל${to.firstName}${a.chatId == null ? '' : ', והלקוח עודכן'}'), findsOneWidget);
      // The toast's timer.
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('another time', () {
    /// The sheet on [a], with every change it sends to the server.
    Future<List<Object?>> open(WidgetTester tester, bool Function(Appointment) which) async {
      final c = container();
      addTearDown(c.dispose);
      final sent = <Object?>[];
      c.read(apiClientProvider).api.dio.interceptors.add(InterceptorsWrapper(onRequest: (o, next) {
        if (o.method == 'PATCH') sent.add(jsonDecode(o.data as String));
        next.next(o);
      }));
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => c.read(calendarDataProvider.future));
      final data = c.read(calendarDataProvider).value!;
      final a = data.appointments.firstWhere((a) => a.isOpen && a.staffId != null && which(a));
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: RescheduleSheet(id: a.id, day: a.day.add(const Duration(days: 40)), minutes: 12 * 60))),
        ),
      ));
      await settle(tester);
      return sent;
    }

    Future<void> confirm(WidgetTester tester) async {
      if (find.bySemanticsLabel('לאשר חריגה').evaluate().isNotEmpty) {
        await tester.tap(find.bySemanticsLabel('לאשר חריגה').last);
        await settle(tester);
      }
      await tester.tap(find.textContaining('העברה ל-'));
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(seconds: 5));
    }

    testWidgets('the customer is told unless staff turn it off', (tester) async {
      final sent = await open(tester, (a) => a.chatId != null);
      expect(tellSwitch(tester).value, isTrue);
      await confirm(tester);
      expect(sent.single, containsPair('notifyCustomer', true));
    });

    testWidgets('turned off, the server is told so', (tester) async {
      final sent = await open(tester, (a) => a.chatId != null);
      await tester.tap(find.bySemanticsLabel('לעדכן את הלקוח').last);
      await settle(tester);
      expect(tellSwitch(tester).value, isFalse);
      await confirm(tester);
      expect(sent.single, containsPair('notifyCustomer', false));
    });

    testWidgets('a customer with no conversation cannot be told, and the sheet says so', (tester) async {
      await open(tester, (a) => a.chatId == null);
      expect(tellSwitch(tester).value, isFalse);
      expect(tellSwitch(tester).onChanged, isNull);
      expect(find.text('ללקוח אין שיחה בוואטסאפ'), findsOneWidget);
    });
  });
}
