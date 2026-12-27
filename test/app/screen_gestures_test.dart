import 'package:companion/app/app_router.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/features/bot_cards/widgets/decision_row.dart';
import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/modals/calendar_sheets.dart';
import 'package:companion/features/calendar/modals/new_appointment_wizard.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/calendar/widgets/calendar_widgets.dart';
import 'package:companion/features/customers/widgets/customer_widgets.dart';
import 'package:companion/features/notifications/state/notifications_state.dart';
import 'package:companion/features/notifications/widgets/notification_widgets.dart';
import 'package:companion/features/payments/modals/payment_modals.dart';
import 'package:companion/features/payments/widgets/payment_widgets.dart';
import 'package:companion/features/projects/modals/project_modals.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/features/projects/widgets/project_widgets.dart';
import 'package:companion/features/waitlist/state/waitlist_state.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/projects/projects_support.dart' show mockApiClient, settleProjects, warmUp;
import '../support/fakes.dart';
import '../support/test_app.dart' show TestApp;

/// The gestures of the other screens, in the whole app over the offline server, on a phone. The chats have their own test.
void main() {
  late TestApp app;

  /// What the calendar takes for now.
  late DateTime now;
  setUp(() => now = DateTime.now());

  Future<GoRouter> open(WidgetTester tester, String path) async {
    // Every glyph of the test font is a full em wide, about twice a real letter.
    tester.platformDispatcher.textScaleFactorTestValue = 0.55;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // A conversation prepares the voice recorder, which has no platform here.
    const recorder = MethodChannel('com.llfbandit.record/messages');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, null));
    await warmUp(tester);
    app = TestApp(
      store: MemoryTokenStore(token: 'r'),
      overrides: [apiClientProvider.overrideWithValue(mockApiClient()), calendarClockProvider.overrideWithValue(() => now)],
    );
    await app.pump(tester, size: const Size(390, 844));
    final router = app.container.read(routerProvider)..go(path);
    await settleProjects(tester);
    return router;
  }

  /// The springs move by a frame at a time, however long a pump is.
  Future<void> rest(WidgetTester tester) async {
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await settleProjects(tester);
  }

  Future<void> pull(WidgetTester tester, Finder f, double dx) async {
    final at = tester.getRect(f);
    final finger = await tester.startGesture(Offset(dx < 0 ? at.right - 40 : at.left + 40, at.center.dy));
    for (var i = 0; i < 16; i++) {
      await finger.moveBy(Offset(dx / 16, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 100));
    await finger.up();
    await rest(tester);
  }

  Future<void> hold(WidgetTester tester, Finder f) async {
    final finger = await tester.startGesture(tester.getTopLeft(f) + const Offset(60, 20));
    await tester.pump(AppLift.hold + const Duration(milliseconds: 20));
    await finger.up();
    await settleProjects(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await rest(tester);
  }

  /// Lets a toast leave, so that no timer of it is left behind.
  Future<void> quiet(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await settleProjects(tester);
  }

  String where(GoRouter r) => r.routerDelegate.currentConfiguration.last.matchedLocation;

  /// What a pull shows on the ink, not what the card says.
  Finder ink(String label) => find.descendant(of: find.byType(AppPullRow), matching: find.text(label));

  group('calendar', () {
    /// Opens the day of the first appointment that fits, [before] or after its time.
    Future<(Appointment, Finder, GoRouter)> appointment(WidgetTester tester, bool Function(Appointment a) fits, {bool before = true}) async {
      final router = await open(tester, '/calendar');
      final data = app.container.read(calendarDataProvider).value!;
      final a = data.appointments.firstWhere((a) => fits(a) && !data.isClosed(a.day));
      now = before ? a.start.subtract(const Duration(hours: 20)) : a.end.add(const Duration(minutes: 5));
      app.container.invalidate(calendarClockProvider);
      app.container.read(calendarFocusProvider.notifier).openDay(a.day);
      await rest(tester);
      final card = find.byWidgetPredicate((w) => w is CalApptTile && w.appt.id == a.id);
      await tester.ensureVisible(card);
      await rest(tester);
      return (a, card, router);
    }

    ApptStatus statusOf(Appointment a) => app.container.read(appointmentProvider(a.id))!.status;

    testWidgets('a full pull confirms a pending appointment, and asks first because the customer hears of it', (tester) async {
      final (a, card, _) = await appointment(tester, (a) => a.status == ApptStatus.pending);
      await pull(tester, card, 290);
      expect(find.text('לאשר את התור?'), findsOneWidget);
      await tap(tester, find.text('חזרה'));
      expect(statusOf(a), ApptStatus.pending);
      await pull(tester, card, 290);
      await tap(tester, find.widgetWithText(AppButton, 'אישור התור'));
      expect(statusOf(a), ApptStatus.confirmed);
      await quiet(tester);
    });

    testWidgets('before its time a confirmed one is moved, after it a session is closed', (tester) async {
      bool session(Appointment a) => a.status == ApptStatus.confirmed && a.kind == ApptKind.session;
      final (_, card, _) = await appointment(tester, session);
      await pull(tester, card, 290);
      expect(find.byType(RescheduleSheet), findsOneWidget);
    });

    testWidgets('once it started, a full pull closes the session and the second action says nobody came', (tester) async {
      bool session(Appointment a) => a.status == ApptStatus.confirmed && a.kind == ApptKind.session;
      final (a, card, _) = await appointment(tester, session, before: false);
      await pull(tester, card, 150);
      expect(ink('סגירה'), findsOneWidget);
      await tap(tester, ink('לא הגיע'));
      expect(find.text('הלקוח לא הגיע?'), findsOneWidget);
      await tap(tester, find.text('חזרה'));
      expect(statusOf(a), ApptStatus.confirmed);
      await pull(tester, card, 290);
      expect(find.byType(CloseSessionSheet), findsOneWidget);
    });

    testWidgets('a pull to the left goes across to the conversation', (tester) async {
      final (a, card, router) = await appointment(tester, (a) => a.chatId != null);
      await pull(tester, card, -290);
      expect(where(router), '/chats/${a.chatId}');
    });

    testWidgets('held, the card offers all of it; cancelling is only there and asks', (tester) async {
      final (a, card, _) = await appointment(tester, (a) => a.isOpen && a.projectId != null);
      await hold(tester, card);
      for (final label in ['פרטי התור', 'העברת מועד', 'עריכת פרטי התור', 'כרטיס הלקוח', 'פתיחת הפרויקט', 'ביטול התור']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tap(tester, find.text('ביטול התור'));
      expect(find.text('לבטל את התור?'), findsOneWidget);
      await tap(tester, find.widgetWithText(AppButton, 'ביטול התור'));
      expect(statusOf(a), ApptStatus.cancelled);
      await quiet(tester);
    });

    testWidgets('a time block is pulled to be deleted, and asks', (tester) async {
      await open(tester, '/calendar');
      final block = app.container.read(calendarDataProvider).value!.blocks.first;
      app.container.read(calendarFocusProvider.notifier).openDay(block.day);
      await rest(tester);
      final card = find.byWidgetPredicate((w) => w is CalBlockTile && w.block.id == block.id);
      await tester.ensureVisible(card);
      await rest(tester);
      await pull(tester, card, 290);
      expect(find.text('למחוק את החסימה?'), findsOneWidget);
      await tap(tester, find.widgetWithText(AppButton, 'מחיקה'));
      expect(card, findsNothing);
      await quiet(tester);
    });

    testWidgets('the strip of days turns by a week, the month by a month, each to its own side', (tester) async {
      await open(tester, '/calendar');
      final focus = app.container.read(calendarFocusProvider.notifier);
      DateTime day() => app.container.read(calendarFocusProvider).day;
      DateTime month() => app.container.read(calendarFocusProvider).month;
      final start = day();
      // The next week comes from the left, so the finger goes right.
      await pull(tester, find.byType(CalDayStrip), 200);
      expect(day(), DateTime(start.year, start.month, start.day + 7));
      await pull(tester, find.byType(CalDayStrip), -200);
      await pull(tester, find.byType(CalDayStrip), -200);
      expect(day(), DateTime(start.year, start.month, start.day - 7));
      await pull(tester, find.byType(CalDayStrip), 60);
      expect(day(), DateTime(start.year, start.month, start.day - 7), reason: 'too short a pull springs back');

      focus
        ..today()
        ..setView(CalendarView.month);
      await rest(tester);
      await pull(tester, find.byType(CalMonthGrid), 200);
      expect(month(), DateTime(start.year, start.month + 1));
      expect(find.byType(CalMonthGrid), findsOneWidget);
    });
  });

  group('projects', () {
    Finder card(String id) => find.byWidgetPredicate((w) => w is ProjectCard && w.project.projectId == id);

    testWidgets('a project with a session that waits is closed by a full pull', (tester) async {
      await open(tester, '/projects');
      final p = app.container.read(visibleProjectsProvider)!.firstWhere((p) => p.awaitingClose != null);
      await tester.ensureVisible(card(p.projectId));
      await pull(tester, card(p.projectId), 290);
      expect(find.byType(CloseSessionSheet), findsOneWidget);
    });

    testWidgets('across to the customer, and its details are edited without opening it', (tester) async {
      final router = await open(tester, '/projects');
      final p = app.container.read(visibleProjectsProvider)!.firstWhere((p) => !p.closed && p.awaitingClose == null && p.nextAppointmentAt == null && p.stage == 'inquiry');
      await tester.ensureVisible(card(p.projectId));
      await pull(tester, card(p.projectId), 290);
      expect(find.byType(EditProjectSheet), findsOneWidget);
      await tap(tester, find.text('ביטול'));
      await pull(tester, card(p.projectId), -150);
      await tap(tester, ink('לקוח'));
      expect(where(router), '/customers/${p.customerId}');
    });

    testWidgets('held, it offers what its page offers; losing it asks for a reason', (tester) async {
      await open(tester, '/projects');
      final p = app.container.read(visibleProjectsProvider)!.first;
      await hold(tester, card(p.projectId));
      for (final label in ['פתיחת הפרויקט', 'כרטיס הלקוח', 'עריכת פרטים', 'העברה למקעקע אחר', 'סימון כהושלם', 'סימון כאבוד']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tap(tester, find.text('סימון כאבוד'));
      expect(find.byType(MarkLostSheet), findsOneWidget);
    });

    testWidgets('a customer without a project gets a first appointment', (tester) async {
      await open(tester, '/projects');
      app.container.read(projectsTabProvider.notifier).set(1);
      await rest(tester);
      await pull(tester, find.byType(LeadTile).first, 290);
      expect(find.byType(NewAppointmentSheet), findsOneWidget);
    });

    testWidgets('an appointment on the project\'s page opens its details', (tester) async {
      await open(tester, '/projects');
      final p = app.container.read(visibleProjectsProvider)!.firstWhere((p) => p.nextAppointmentAt != null);
      app.container.read(routerProvider).go('/projects/${p.projectId}');
      await rest(tester);
      await tester.dragUntilVisible(find.byType(ApptTile), find.byType(Scrollable).last, const Offset(0, -200));
      final tile = find.byType(ApptTile).first;
      await tester.ensureVisible(tile);
      await rest(tester);
      await pull(tester, tile, -290);
      expect(find.byType(AppointmentDetailsSheet), findsOneWidget);
    });
  });

  testWidgets('a customer is pulled to book for them', (tester) async {
    await open(tester, '/customers');
    await pull(tester, find.byType(CustomerRow).first, 290);
    expect(find.byType(NewAppointmentSheet), findsOneWidget);
  });

  testWidgets('a notification is read to the left and leaves to the right, with a way back', (tester) async {
    await open(tester, '/notifications');
    List<bool> read() => [for (final n in app.container.read(notificationListProvider).value!.items) n.read];
    Finder row(int i) => find.byType(NotificationRow).at(i);
    expect(read().first, isFalse);
    await pull(tester, row(0), -290);
    expect(read().first, isTrue);
    final first = tester.widget<NotificationRow>(row(0)).notification.id;
    await pull(tester, row(0), 290);
    expect(tester.widget<NotificationRow>(row(0)).notification.id, isNot(first));
    await tap(tester, find.text('ביטול'));
    expect(tester.widget<NotificationRow>(row(0)).notification.id, first);
    await quiet(tester);
  });

  testWidgets('a decision does its own filled button by a pull', (tester) async {
    await open(tester, '/chats/decisions');
    final row = find.byWidgetPredicate((w) => w is DecisionRow && w.decision.parked != null).first;
    await tester.ensureVisible(row);
    await rest(tester);
    await pull(tester, row, 150);
    expect(ink('מענה'), findsOneWidget);
    await tap(tester, ink('מענה'));
    expect(find.text('תשובה ללקוח'), findsOneWidget);
  });

  testWidgets('a person in line gets an appointment, or is taken off after a question', (tester) async {
    await open(tester, '/waitlist');
    final entry = app.container.read(visibleWaitlistProvider)!.first;
    Finder row() => find.byKey(ValueKey(entry.id));
    await pull(tester, row(), 150);
    await tap(tester, ink('הוצאה'));
    await tap(tester, find.widgetWithText(AppButton, 'הוצאה'));
    expect(row(), findsNothing);
    await quiet(tester);
    final next = app.container.read(visibleWaitlistProvider)!.first;
    await pull(tester, find.byKey(ValueKey(next.id)), 290);
    expect(find.byType(NewAppointmentSheet), findsOneWidget);
  });

  testWidgets('a deposit that arrived is marked from the list', (tester) async {
    await open(tester, '/payments');
    await tap(tester, find.text('מקדמות'));
    await pull(tester, find.byType(DepositTile).first, 290);
    expect(find.byType(DepositSheet), findsOneWidget);
  });
}
