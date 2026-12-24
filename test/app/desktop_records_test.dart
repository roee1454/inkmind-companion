import 'package:companion/app/app_router.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/features/calendar/widgets/appointment_table.dart';
import 'package:companion/features/customers/modals/blacklist_modals.dart';
import 'package:companion/features/customers/screens/customer_record.dart';
import 'package:companion/features/customers/widgets/blacklist_widgets.dart';
import 'package:companion/features/projects/screens/project_record.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/features/projects/widgets/project_table.dart';
import 'package:companion/features/projects/widgets/project_widgets.dart' show ProjectCard;
import 'package:companion/features/team/data/team_models.dart' show StaffRole;
import 'package:companion/features/team/data/team_repository.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/projects/projects_support.dart';
import '../features/team/team_support.dart' show FakeTeamRepository, member;
import '../support/fakes.dart';
import '../support/finders.dart';
import '../support/test_app.dart' show TestApp;

/// The pages of a project, a customer and an artist on a computer, in the whole app over the offline server: each shows
/// what is related to it, and every one of those is a link that opens it.
void main() {
  // Tall, so the lazy page builds to its end.
  const computer = Size(1920, 2600);

  Future<(TestApp, GoRouter)> open(WidgetTester tester, String path, {Size size = computer}) async {
    // Every glyph of the test font is a full em wide, about twice a real letter.
    tester.platformDispatcher.textScaleFactorTestValue = 0.55;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // A conversation prepares the voice recorder, which has no platform here.
    const recorder = MethodChannel('com.llfbandit.record/messages');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, (_) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(recorder, null));
    await warmUp(tester);
    final app = TestApp(
      store: MemoryTokenStore(token: 'r'),
      overrides: [
        apiClientProvider.overrideWithValue(mockApiClient()),
        // The ids the offline calendar and projects name.
        teamRepositoryProvider.overrideWithValue(
          FakeTeamRepository(members: [member('mock-staff-owner', 'רואי חיילי', role: StaffRole.owner, calendar: true), member('mock-staff-3', 'מיכל לוי', calendar: true)]),
        ),
      ],
    );
    await app.pump(tester, size: size);
    final router = app.container.read(routerProvider)..go(path);
    await settleProjects(tester);
    return (app, router);
  }

  Future<void> follow(WidgetTester tester, Finder link) async {
    await tester.ensureVisible(link);
    await tester.tap(link);
    await settleProjects(tester);
  }

  // The page left behind stays in the tree for a while: only what can be clicked counts.
  Finder linkRow(String label) => find.descendant(of: find.byType(AppLinkList), matching: find.text(label)).hitTestable();

  testWidgets('opening a project keeps the page of the list it was picked from, and so does going back', (tester) async {
    final (app, router) = await open(tester, '/projects', size: const Size(1440, 900));
    // The page left behind stays in the tree: only what can be clicked counts.
    AppPager pager() => tester.widget<AppPager>(find.ancestor(of: find.bySemanticsLabel('העמוד הקודם').hitTestable(), matching: find.byType(AppPager)));
    Future<void> next() => follow(tester, find.bySemanticsLabel('העמוד הבא').hitTestable());
    expect(pager().page, 0);
    await next();
    expect(pager().page, 1);

    final card = find.byType(ProjectCard).hitTestable().first;
    final id = tester.widget<ProjectCard>(card).project.projectId;
    await tester.tap(card);
    await settleProjects(tester);
    expect(app.location, '/projects/$id');
    expect(pager().page, 1, reason: 'the list does not jump to its first page under the click');

    await next();
    expect(pager().page, 2);
    router.go('/projects');
    await settleProjects(tester);
    expect(pager().page, 2, reason: 'both copies of the list show the same page');
    expect(tester.takeException(), isNull);
  });

  group('a customer', () {
    testWidgets('shows projects, appointments, payments and the health declaration', (tester) async {
      await open(tester, '/customers/cust-1');
      final page = find.byType(CustomerRecord);
      expect(page, findsOneWidget);
      for (final t in ['פרויקטים (2)', 'תורים (12)', 'כסף', 'תשלומים (5)', 'הצהרת בריאות', 'קשור ללקוח', 'פרטים']) {
        expect(find.descendant(of: page, matching: find.text(t)), findsOneWidget, reason: t);
      }
      expect(find.text('לטקס'), findsOneWidget, reason: 'the allergy is on the page itself');
      expect(tester.widget<ProjectTable>(find.byType(ProjectTable)).lines, hasLength(2));
    });

    testWidgets('every answer of the declaration is a click away', (tester) async {
      await open(tester, '/customers/cust-1');
      await follow(tester, find.text('כל 11 התשובות'));
      expect(find.textContaining('תרופות'), findsWidgets);
    });

    testWidgets('a project, the conversation and the artist open from it', (tester) async {
      final (app, router) = await open(tester, '/customers/cust-1');
      await follow(tester, find.descendant(of: find.byType(ProjectTable), matching: find.text('כיסוי קעקוע ישן')));
      expect(app.location, startsWith('/projects/'));
      expect(find.byType(ProjectRecord), findsOneWidget);

      router.go('/customers/cust-1');
      await settleProjects(tester);
      await follow(tester, linkRow('השיחה עם דנה לוי'));
      expect(app.location, startsWith('/chats/'));

      router.go('/customers/cust-1');
      await settleProjects(tester);
      await follow(tester, linkRow('מיכל לוי'));
      expect(app.location, '/team?member=mock-staff-3');
    });

    testWidgets('more appointments open in place', (tester) async {
      await open(tester, '/customers/cust-1');
      final table = find.byType(AppointmentTable);
      expect(find.descendant(of: table, matching: find.text('עוד 6 תורים')), findsOneWidget);
      await follow(tester, find.text('עוד 6 תורים'));
      expect(find.text('עוד 6 תורים'), findsNothing);
      expect(find.descendant(of: table, matching: find.bySemanticsLabel('אפשרויות נוספות')), findsNWidgets(12));
    });

    testWidgets('one who never signed is told what that stops', (tester) async {
      await open(tester, '/customers/cust-2');
      expect(find.byType(CustomerRecord), findsOneWidget);
      expect(find.text('כל 11 התשובות'), findsNothing);
      expect(find.byType(AppointmentTable).evaluate().length + find.text('אין תורים עדיין.').evaluate().length, 1);
    });

    testWidgets('a blacklisted one carries the warning across the page; anyone else can be marked from it', (tester) async {
      final (_, router) = await open(tester, '/customers/cust-2');
      final page = find.byType(CustomerRecord);
      expect(find.descendant(of: page, matching: find.byType(BlacklistBadge)), findsOneWidget);
      expect(find.descendant(of: page, matching: find.text('הברזה מתור')), findsOneWidget);
      expect(find.descendant(of: page, matching: find.text('סימון כלקוח מושחר')), findsNothing);

      router.go('/customers/cust-1');
      await settleProjects(tester);
      expect(find.byType(BlacklistBlock).hitTestable(), findsNothing);
      await follow(tester, find.text('סימון כלקוח מושחר').hitTestable());
      expect(find.byType(BlacklistFormSheet), findsOneWidget);
    });
  });

  group('a project', () {
    testWidgets('leads to the customer, the artist and the conversation from its header', (tester) async {
      final (app, router) = await open(tester, '/projects/p-1');
      expect(find.byType(ProjectRecord), findsOneWidget);
      await follow(tester, find.descendant(of: find.byType(RecordHeader), matching: find.text('דנה לוי')));
      expect(app.location, '/customers/cust-1');
      for (final (link, to) in [('רואי חיילי', '/team'), ('שיחה בוואטסאפ', '/chats/')]) {
        router.go('/projects/p-1');
        await settleProjects(tester);
        await follow(tester, find.descendant(of: find.byType(RecordHeader), matching: find.text(link)).hitTestable());
        expect(app.location, startsWith(to), reason: link);
      }
    });

    testWidgets('its health declaration opens with every answer', (tester) async {
      await open(tester, '/projects/p-1');
      expect(find.textContaining('תרופות'), findsNothing);
      await follow(tester, find.descendant(of: find.byType(AppLinkList), matching: find.textContaining('הצהרת בריאות חתומה')).hitTestable());
      expect(find.textContaining('תרופות'), findsWidgets);
    });

    testWidgets('its next appointment opens the calendar on that day', (tester) async {
      final (app, _) = await open(tester, '/projects/p-1');
      await follow(tester, linkRow('התור הבא ביומן'));
      expect(app.location, startsWith('/calendar?day='));
    });
  });

  group('an artist', () {
    testWidgets('shows what is ahead, soonest first after the sessions that wait to be closed', (tester) async {
      await open(tester, '/team?member=mock-staff-3');
      final lines = tester.widget<AppointmentTable>(find.byType(AppointmentTable)).lines;
      final waiting = lines.takeWhile((l) => l.waiting).length;
      expect(waiting, greaterThan(0));
      expect(lines.skip(waiting).where((l) => l.waiting), isEmpty);
      final ahead = [for (final l in lines.skip(waiting)) l.start];
      expect(ahead, orderedEquals([...ahead]..sort()));
      expect(find.text('מחכים לסגירה'), findsOneWidget);
    });

    testWidgets('leads to their calendar and to their projects', (tester) async {
      final (app, router) = await open(tester, '/team?member=mock-staff-3');
      await follow(tester, linkRow('היומן של מיכל'));
      expect(app.location, startsWith('/calendar?day='));
      expect(app.location, endsWith('staff=mock-staff-3'));
      router.go('/team?member=mock-staff-3');
      await settleProjects(tester);
      await follow(tester, linkRow('כל הפרויקטים של מיכל'));
      expect(app.location, startsWith('/projects'));
      expect(app.container.read(projectQueryProvider), 'מיכל לוי');
    });
  });

  testWidgets('a small computer window shows the card a phone does, beside the list', (tester) async {
    await open(tester, '/customers/cust-1', size: const Size(1100, 2600));
    expect(find.byType(CustomerRecord), findsNothing);
    expect(find.text('דנה לוי'), findsWidgets);
    expect(topLocation(GoRouter.of(tester.element(find.text('דנה לוי').first))).path, '/customers/cust-1');
  });
}
