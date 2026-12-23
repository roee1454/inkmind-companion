import 'dart:ui' show Size;

import 'package:companion/app/app_router.dart';
import 'package:companion/core/routing/route_guard.dart';
import 'package:companion/features/bot_cards/screens/decisions_screen.dart';
import 'package:companion/features/home/screens/home_screen.dart';
import 'package:companion/features/settings/screens/closures_screen.dart';
import 'package:companion/features/settings/screens/customer_tracking_screen.dart';
import 'package:companion/features/settings/screens/settings_screen.dart';
import 'package:companion/features/waitlist/screens/waitlist_screen.dart';
import 'package:companion/features/analytics/screens/analytics_screen.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/features/shell/destinations.dart';
import 'package:companion/features/shell/widgets/destination_page.dart';
import 'package:companion/ui/ui.dart';
import 'package:companion/features/chats/screens/inbox_screen.dart';
import 'package:companion/features/chats/screens/thread_screen.dart';
import 'package:companion/features/customers/screens/customers_screen.dart';
import 'package:companion/features/calendar/screens/calendar_screen.dart';
import 'package:companion/features/notifications/screens/notifications_screen.dart';
import 'package:companion/features/payments/screens/payments_screen.dart';
import 'package:companion/features/projects/screens/projects_screen.dart';
import 'package:companion/features/team/screens/team_screen.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/finders.dart';
import '../../support/test_app.dart';

Future<TestApp> signedIn(WidgetTester tester, {Size size = const Size(390, 844)}) async {
  final app = TestApp(store: MemoryTokenStore(token: 'r'));
  await app.pump(tester, size: size);
  return app;
}

Future<void> open(TestApp app, WidgetTester tester, String url) async {
  app.container.read(routerProvider).go(url);
  await settle(tester);
}

/// The page a destination opens: the real screen of the destinations that have one, else the placeholder.
Finder page(Destination d) => switch (d.path) {
  Paths.settings => find.byType(SettingsScreen),
  Paths.closures => find.byType(ClosuresScreen),
  Paths.waitlist => find.byType(WaitlistScreen),
  Paths.home => find.byType(HomeScreen),
  Paths.analytics => find.byType(AnalyticsScreen),
  '/chats' => find.byType(InboxScreen),
  '/team' => find.byType(TeamScreen),
  '/customers' => find.byType(CustomersScreen),
  '/calendar' => find.byType(CalendarScreen),
  '/projects' => find.byType(ProjectsScreen),
  '/notifications' => find.byType(NotificationsScreen),
  '/payments' => find.byType(PaymentsScreen),
  _ => find.byWidgetPredicate((w) => w is DestinationPage && w.destination.path == d.path),
};

void main() {
  group('the destination list', () {
    test('has unique paths, three tabs and the rest under More', () {
      expect({for (final d in destinations) d.path}, hasLength(destinations.length));
      expect(tabDestinations.map((d) => d.label), ['שיחות', 'יומן', 'פרויקטים']);
      expect(moreDestinations, hasLength(destinations.length - 4));
      expect(moreDestinations.map((d) => d.path), isNot(contains(Paths.home)), reason: 'the home page is for computers only');
    });

    test('a path under a destination belongs to it', () {
      expect(destinationFor('/chats')?.label, 'שיחות');
      expect(destinationFor('/chats/123?x=1')?.label, 'שיחות');
      expect(destinationFor('/nope'), isNull);
      expect(destinationFor('/chatsX'), isNull);
    });
  });

  group('phone', () {
    testWidgets('shows the three tabs and More, conversations selected', (tester) async {
      await signedIn(tester);
      final nav = tester.widget<AppBottomNav>(find.byType(AppBottomNav));
      expect(nav.items.map((i) => i.label), ['שיחות', 'יומן', 'פרויקטים', 'עוד']);
      expect(nav.index, 0);
      expect(find.byType(SideNavigation), findsNothing);
    });

    testWidgets('a tab opens its page and is selected', (tester) async {
      final app = await signedIn(tester);
      await tester.tap(find.descendant(of: find.byType(AppBottomNav), matching: find.text('יומן')));
      await settle(tester);
      expect(app.location, '/calendar');
      expect(tester.widget<AppBottomNav>(find.byType(AppBottomNav)).index, 1);
    });

    testWidgets('More lists the rest, opens the chosen page and stays selected', (tester) async {
      final app = await signedIn(tester);
      await tester.tap(find.descendant(of: find.byType(AppBottomNav), matching: find.text('עוד')));
      await settle(tester);
      for (final d in moreDestinations) {
        expect(find.text(d.label), findsWidgets, reason: d.label);
      }
      await tester.tap(find.text('תשלומים'));
      await settle(tester);
      expect(app.location, '/payments');
      expect(find.byType(AppBottomNav), findsNothing, reason: 'a page under More stands alone');
      expect(find.bySemanticsLabel('חזרה'), findsOneWidget);
    });
  });

  group('wide', () {
    testWidgets('shows every destination in the side navigation and no bottom bar', (tester) async {
      await signedIn(tester, size: const Size(1440, 900));
      expect(find.byType(AppBottomNav), findsNothing);
      final nav = tester.widget<SideNavigation>(find.byType(SideNavigation));
      expect(nav.items.map((i) => i.label), [for (final d in destinations) d.label]);
      expect(nav.profileName, 'דנה כהן');
      expect(nav.profileRole, 'בעלים');
      expect(nav.profileInitials, 'דכ');
    });

    testWidgets('choosing an item opens its page and selects it', (tester) async {
      final app = await signedIn(tester, size: const Size(1440, 900));
      // The opening's ink builds the navigation; a row can be chosen once it is there.
      await settle(tester);
      await settle(tester);
      await settle(tester);
      await tester.tap(find.descendant(of: find.byType(SideNavItem), matching: find.text('הגדרות')));
      await settle(tester);
      expect(app.location, '/settings/whatsapp', reason: 'on a computer the settings open with their first page');
      expect(tester.widget<SideNavigation>(find.byType(SideNavigation)).index, destinations.length - 1);
    });

    testWidgets('a window a little over the desktop width has the side navigation and no tab bar', (tester) async {
      // The content area beside the side navigation is narrower than the desktop width; the tab bar went by it.
      final app = await signedIn(tester, size: const Size(1100, 800));
      for (final path in ['/chats', '/calendar', '/projects']) {
        await open(app, tester, path);
        expect(find.byType(SideNavigation), findsOneWidget, reason: path);
        expect(find.byType(AppBottomNav), findsNothing, reason: path);
      }
    });

    testWidgets('a page that covers the phone screen opens beside the side navigation', (tester) async {
      final app = await signedIn(tester, size: const Size(1440, 900));
      await open(app, tester, '/settings/tracking');
      expect(find.byType(SideNavigation), findsOneWidget, reason: 'the navigation never disappears on a computer');
      expect(find.byType(SettingsScreen), findsOneWidget, reason: 'the settings list stays beside the page it opened');
      expect(find.byType(CustomerTrackingScreen), findsOneWidget);
      expect(find.bySemanticsLabel('חזרה'), findsNothing, reason: 'beside the list, a page needs no way back to it');
      expect(tester.widget<SideNavigation>(find.byType(SideNavigation)).index, destinations.length - 1);
    });

    testWidgets('opens on the home page, which a phone never shows', (tester) async {
      final app = await signedIn(tester, size: const Size(1440, 900));
      expect(app.location, '/home');
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.widget<SideNavigation>(find.byType(SideNavigation)).index, 0);
      for (final title in ['מחכה לך', 'היום ביומן', 'כסף פתוח', 'פרויקטים שמחכים לצעד הבא', 'רשימת המתנה']) {
        expect(find.descendant(of: find.byType(HomeScreen), matching: find.text(title)), findsOneWidget, reason: title);
      }
    });

    testWidgets('a conversation opens beside the list, and another one replaces it in place', (tester) async {
      final app = await signedIn(tester, size: const Size(1440, 900));
      await open(app, tester, '/chats/c1');
      expect(find.byType(SideNavigation), findsOneWidget);
      expect(tester.widget<InboxScreen>(find.byType(InboxScreen).last).selectedId, 'c1');
      expect(tester.widget<ThreadScreen>(find.byType(ThreadScreen)).embedded, isTrue);
      await open(app, tester, '/chats/c2');
      expect(app.location, '/chats/c2');
      expect(tester.widget<ThreadScreen>(find.byType(ThreadScreen)).chatId, 'c2');
    });
  });

  testWidgets('on a phone a conversation is its own page, over the bottom bar', (tester) async {
    final app = await signedIn(tester);
    await open(app, tester, '/chats/c1');
    expect(tester.widget<ThreadScreen>(find.byType(ThreadScreen)).embedded, isFalse);
    expect(find.byType(SideNavigation), findsNothing);
    expect(find.byType(AppBottomNav).hitTestable(), findsNothing);
  });

  group('back', () {
    testWidgets('the system back from a page of the navigation goes to the conversations, then leaves', (tester) async {
      final app = await signedIn(tester);
      await open(app, tester, '/calendar');
      expect(await tester.binding.handlePopRoute(), isTrue, reason: 'handled inside the app');
      await settle(tester);
      expect(app.location, '/chats');
      expect(await tester.binding.handlePopRoute(), isFalse, reason: 'from the landing page the app is left');
    });

    testWidgets('a settings page pops to the list before the shell is asked, and the button does the same', (tester) async {
      final app = await signedIn(tester);
      await open(app, tester, '/settings/tracking');
      expect(find.byType(AppBottomNav), findsNothing, reason: 'a page with a back arrow covers the navigation');
      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);
      expect(app.location, '/settings');

      await open(app, tester, '/settings/customer-bot');
      await tester.tap(find.bySemanticsLabel('חזרה'));
      await settle(tester);
      expect(app.location, '/settings');
      expect(find.bySemanticsLabel('חזרה'), findsOneWidget, reason: 'the list is a page under More: back arrow, no bar');
      expect(find.byType(AppBottomNav), findsNothing);
    });
  });

  group('admins only', () {
    const artist = SessionStaff(id: 's2', name: 'מיכל לוי', email: 'michal@studio.com', phone: null, role: StaffRole.staff, isAdmin: false);
    Future<TestApp> signedInAsArtist(WidgetTester tester, Size size) async {
      final auth = FakeAuthRepository()..onRefresh = (_) => const AuthSession(accessToken: 'a', refreshToken: 'r', staff: artist);
      final app = TestApp(store: MemoryTokenStore(token: 'r'), auth: auth);
      await app.pump(tester, size: size);
      return app;
    }

    test('the analytics are an admins\' page', () {
      expect(listedDestinations(admin: true), destinations);
      expect([for (final d in destinations) if (d.adminOnly) d.path], [Paths.analytics]);
      expect(listedDestinations(admin: false).map((d) => d.path), isNot(contains(Paths.analytics)));
    });

    testWidgets('More lists the analytics for an owner and not for the rest of the team', (tester) async {
      await signedIn(tester);
      await tester.tap(find.descendant(of: find.byType(AppBottomNav), matching: find.text('עוד')));
      await settle(tester);
      expect(find.text('אנליטיקה'), findsOneWidget);
    });

    testWidgets('a member who is not an admin sees no analytics under More or in the side navigation', (tester) async {
      await signedInAsArtist(tester, const Size(390, 844));
      await tester.tap(find.descendant(of: find.byType(AppBottomNav), matching: find.text('עוד')));
      await settle(tester);
      expect(find.text('רשימת המתנה'), findsOneWidget);
      expect(find.text('אנליטיקה'), findsNothing);
    });

    testWidgets('the side navigation of a member who is not an admin leaves the analytics out', (tester) async {
      await signedInAsArtist(tester, const Size(1440, 900));
      final nav = tester.widget<SideNavigation>(find.byType(SideNavigation));
      expect(nav.items.map((i) => i.label), [for (final d in listedDestinations(admin: false)) d.label]);
    });
  });

  group('deep links', () {
    testWidgets('every destination opens by its path', (tester) async {
      final app = await signedIn(tester);
      for (final d in destinations) {
        if (d.desktopOnly) continue;
        await open(app, tester, d.path);
        expect(app.location, d.path, reason: d.path);
        expect(page(d), findsOneWidget, reason: d.path);
      }
    });

    testWidgets('the home page of a computer sends a phone to the conversations', (tester) async {
      final app = await signedIn(tester);
      await open(app, tester, '/home');
      expect(app.location, '/chats');
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('an address the app does not know opens the conversations', (tester) async {
      final app = await signedIn(tester);
      await open(app, tester, '/chats');
      await open(app, tester, '/definitely-not-a-page');
      expect(app.location, '/chats');
    });

    testWidgets('the decisions open over the inbox, and the old decision-cards link of a notification leads there', (tester) async {
      final app = await signedIn(tester);
      await open(app, tester, '/bot-cards');
      expect(app.location, Paths.decisions);
      expect(find.byType(DecisionsScreen), findsOneWidget);
    });

    testWidgets('a link opened while signed out leads to login and back to the page after signing in', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await open(app, tester, '/chats');
      expect(app.location, '/login?from=%2Fchats');
      await tester.tap(googleButton('התחברות עם Google'));
      await settle(tester);
      await settle(tester);
      expect(app.location, '/chats');
      expect(page(destinations.firstWhere((d) => d.path == '/chats')), findsOneWidget);
    });

    testWidgets('a signed-out visitor who opens an invite link at startup lands on it, not on login', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await open(app, tester, '/splash?from=%2Finvite%3Ftoken%3Dabc');
      expect(app.location, '/invite?token=abc');
    });

    testWidgets('a link opened at startup, before the session is known, is kept', (tester) async {
      final app = TestApp(store: MemoryTokenStore(token: 'r'));
      await app.pump(tester);
      // Simulate the app starting on a link by resetting to the splash with it as the target.
      await open(app, tester, '/splash?from=%2Fcustomers');
      expect(app.location, '/customers');
    });
  });

  testWidgets('settings has the sign-out button', (tester) async {
    final app = await signedIn(tester);
    await open(app, tester, '/settings');
    await tester.scrollUntilVisible(
      button('התנתקות'),
      300,
      scrollable: find.descendant(of: find.byType(AppRefresh), matching: find.byType(Scrollable)).first,
    );
    expect(button('התנתקות'), findsOneWidget);
  });
}
