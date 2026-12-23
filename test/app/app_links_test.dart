import 'package:companion/app/app_router.dart';
import 'package:companion/core/routing/app_links.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/customers/screens/customer_screen.dart';
import 'package:companion/features/customers/screens/customers_screen.dart';
import 'package:companion/features/customers/state/customers_state.dart';
import 'package:companion/features/projects/screens/project_screen.dart';
import 'package:companion/features/projects/screens/projects_screen.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/features/team/screens/team_screen.dart';
import 'package:companion/features/team/data/team_repository.dart';
import 'package:companion/features/team/screens/member_pane.dart';
import 'package:companion/features/team/sheets/member_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../features/team/team_support.dart';
import '../support/fakes.dart';
import '../support/finders.dart';
import '../support/test_app.dart';

const _phone = Size(390, 844);
const _computer = Size(1440, 900);

/// The links between records: every record has an address, a computer keeps it while the record stands beside its list,
/// and [AppLinks] opens one from anywhere.
void main() {
  Future<(TestApp, GoRouter)> signedIn(WidgetTester tester, Size size) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'), overrides: [teamRepositoryProvider.overrideWithValue(FakeTeamRepository())]);
    await app.pump(tester, size: size);
    return (app, app.container.read(routerProvider));
  }

  Future<void> next(WidgetTester tester) => tester.pump(const Duration(milliseconds: 400)).then((_) => settle(tester));

  group('addresses', () {
    test('a day of the calendar and a team member are written into the address', () {
      expect(AppLinks.calendarPath(DateTime(2026, 12, 29)), '/calendar?day=2026-12-29');
      expect(AppLinks.calendarPath(DateTime(2027, 1, 7, 16, 30), staffId: 'michal'), '/calendar?day=2027-01-07&staff=michal');
      expect(AppLinks.memberPath('michal'), '/team?member=michal');
      expect(AppLinks.customerPath('u-1'), '/customers/u-1');
      expect(AppLinks.projectPath('p-1'), '/projects/p-1');
      expect(AppLinks.chatPath('c1'), '/chats/c1');
    });

    test('only a real date is read back from an address', () {
      expect(AppLinks.dayOf('2026-12-29'), DateTime(2026, 12, 29));
      expect(AppLinks.dayOf('2026-02-31'), isNull, reason: 'no such day');
      expect(AppLinks.dayOf('29.12.2026'), isNull);
      expect(AppLinks.dayOf(''), isNull);
      expect(AppLinks.dayOf(null), isNull);
    });
  });

  group('on a computer', () {
    testWidgets('a project keeps its address and opens beside the list', (tester) async {
      final (app, router) = await signedIn(tester, _computer);
      router.go('/projects/p-1');
      await next(tester);
      expect(app.location, '/projects/p-1', reason: 'the address is not swapped for the bare list');
      expect(tester.widget<ProjectsScreen>(find.byType(ProjectsScreen).last).selectedId, 'p-1');
      expect(find.byType(ProjectScreen), findsNothing, reason: 'the phone page is not used');
      expect(app.container.read(selectedProjectProvider), 'p-1', reason: 'the bare list opens on the same project next time');
    });

    testWidgets('a customer keeps their address and opens beside the list', (tester) async {
      final (app, router) = await signedIn(tester, _computer);
      router.go('/customers/u-1');
      await next(tester);
      expect(app.location, '/customers/u-1');
      expect(tester.widget<CustomersScreen>(find.byType(CustomersScreen).last).selectedId, 'u-1');
      expect(find.byType(CustomerScreen), findsNothing);
      expect(app.container.read(selectedCustomerProvider), 'u-1');
    });

    testWidgets('a link replaces the page shown, so the address always names what is on screen', (tester) async {
      final (app, router) = await signedIn(tester, _computer);
      router.go('/projects/p-1');
      await next(tester);
      AppLinks.customer(tester.element(find.byType(ProjectsScreen).last), 'u-1');
      await next(tester);
      expect(app.location, '/customers/u-1');
      expect(router.routerDelegate.currentConfiguration.uri.path, '/customers/u-1', reason: 'the browser shows it too');
      expect(find.byType(ProjectsScreen).hitTestable(), findsNothing);
    });

    testWidgets('a link to a team member opens the team on them', (tester) async {
      final (app, router) = await signedIn(tester, _computer);
      router.go('/customers');
      await next(tester);
      AppLinks.member(tester.element(find.byType(CustomersScreen).last), 'michal');
      await next(tester);
      expect(app.location, '/team?member=michal');
      expect(tester.widget<TeamScreen>(find.byType(TeamScreen)).memberId, 'michal');
      expect(tester.widget<MemberPane>(find.byType(MemberPane)).memberId, 'michal', reason: 'beside the list, not the first of it');
      expect(find.byType(MemberSheet), findsNothing, reason: 'the sheet is the phone way');
    });
  });

  group('on a phone', () {
    testWidgets('a record opens as a page over the one shown, and back returns', (tester) async {
      final (_, router) = await signedIn(tester, _phone);
      router.go('/customers');
      await next(tester);
      AppLinks.project(tester.element(find.byType(CustomersScreen)), 'p-1');
      await next(tester);
      expect(topLocation(router).path, '/projects/p-1');
      expect(find.byType(ProjectScreen), findsOneWidget);
      router.pop();
      await next(tester);
      expect(topLocation(router).path, '/customers');
    });

    testWidgets('a team member opens in a sheet over the page shown', (tester) async {
      final (_, router) = await signedIn(tester, _phone);
      router.go('/customers');
      await next(tester);
      AppLinks.member(tester.element(find.byType(CustomersScreen)), 'michal');
      await next(tester);
      expect(topLocation(router).path, '/customers', reason: 'the page under the sheet did not change');
      expect(find.byType(MemberSheet), findsOneWidget);
      expect(find.text('מיכל לוי'), findsOneWidget);
    });

    testWidgets('the address of a team member opens the team with their sheet', (tester) async {
      final (_, router) = await signedIn(tester, _phone);
      router.go('/team?member=michal');
      await next(tester);
      expect(find.byType(TeamScreen), findsOneWidget);
      expect(find.byType(MemberSheet), findsOneWidget);
    });
  });

  group('the calendar', () {
    testWidgets('an address with a day opens the day view of that day, for that artist', (tester) async {
      final (app, router) = await signedIn(tester, _phone);
      router.go('/calendar?day=2027-01-07&staff=michal');
      await next(tester);
      final focus = app.container.read(calendarFocusProvider);
      expect(focus.day, DateTime(2027, 1, 7));
      expect(focus.view, CalendarView.day);
      expect(focus.staffId, 'michal');
    });

    testWidgets('an address without a day leaves the calendar where it was', (tester) async {
      final (app, router) = await signedIn(tester, _phone);
      final before = app.container.read(calendarFocusProvider).day;
      router.go('/calendar?day=tomorrow');
      await next(tester);
      expect(app.container.read(calendarFocusProvider).day, before);
    });

    testWidgets('a link to a day moves a calendar that already stands on that address', (tester) async {
      final (app, router) = await signedIn(tester, _computer);
      router.go('/customers');
      await next(tester);
      final day = DateTime(2027, 1, 7);
      AppLinks.calendarDay(tester.element(find.byType(CustomersScreen).last), day, staffId: 'michal');
      await next(tester);
      expect(app.location, '/calendar?day=2027-01-07&staff=michal');
      // The user walks on to another day, leaves, and follows the same link again.
      app.container.read(calendarFocusProvider.notifier).step(1);
      router.go('/customers');
      await next(tester);
      AppLinks.calendarDay(tester.element(find.byType(CustomersScreen).last), day);
      await next(tester);
      final focus = app.container.read(calendarFocusProvider);
      expect(focus.day, day);
      expect(focus.staffId, isNull, reason: 'a link without an artist shows everybody');
    });
  });
}
