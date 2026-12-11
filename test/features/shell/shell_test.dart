import 'dart:ui' show Size;

import 'package:companion/app/app_router.dart';
import 'package:companion/features/shell/destinations.dart';
import 'package:companion/features/shell/widgets/destination_page.dart';
import 'package:companion/ui/ui.dart';
import 'package:companion/features/chats/screens/inbox_screen.dart';
import 'package:companion/features/customers/screens/customers_screen.dart';
import 'package:companion/features/calendar/screens/calendar_screen.dart';
import 'package:companion/features/projects/screens/projects_screen.dart';
import 'package:companion/features/team/screens/team_screen.dart';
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

Finder page(Destination d) => d.path == '/chats'
    ? find.byType(InboxScreen)
    : d.path == '/team'
    ? find.byType(TeamScreen)
    : d.path == '/customers'
    ? find.byType(CustomersScreen)
    : d.path == '/calendar'
    ? find.byType(CalendarScreen)
    : d.path == '/projects'
    ? find.byType(ProjectsScreen)
    : find.byWidgetPredicate((w) => w is DestinationPage && w.destination.path == d.path);

void main() {
  group('the destination list', () {
    test('has unique paths, four tabs and the rest under More', () {
      expect({for (final d in destinations) d.path}, hasLength(destinations.length));
      expect(tabDestinations.map((d) => d.label), ['שיחות', 'יומן', 'לקוחות', 'התראות']);
      expect(moreDestinations, hasLength(destinations.length - 4));
    });

    test('a path under a destination belongs to it', () {
      expect(destinationFor('/chats')?.label, 'שיחות');
      expect(destinationFor('/chats/123?x=1')?.label, 'שיחות');
      expect(destinationFor('/nope'), isNull);
      expect(destinationFor('/chatsX'), isNull);
    });
  });

  group('phone', () {
    testWidgets('shows the four tabs and More, conversations selected', (tester) async {
      await signedIn(tester);
      final nav = tester.widget<AppBottomNav>(find.byType(AppBottomNav));
      expect(nav.items.map((i) => i.label), ['שיחות', 'יומן', 'לקוחות', 'התראות', 'עוד']);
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
      expect(tester.widget<AppBottomNav>(find.byType(AppBottomNav)).index, 4);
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
      await tester.tap(find.descendant(of: find.byType(SideNavigation), matching: find.text('הגדרות')));
      await settle(tester);
      expect(app.location, '/settings');
      expect(tester.widget<SideNavigation>(find.byType(SideNavigation)).index, destinations.length - 1);
    });
  });

  group('deep links', () {
    testWidgets('every destination opens by its path', (tester) async {
      final app = await signedIn(tester);
      for (final d in destinations) {
        await open(app, tester, d.path);
        expect(app.location, d.path, reason: d.path);
        expect(page(d), findsOneWidget, reason: d.path);
      }
    });

    testWidgets('an address the app does not know opens the conversations', (tester) async {
      final app = await signedIn(tester);
      await open(app, tester, '/chats');
      await open(app, tester, '/definitely-not-a-page');
      expect(app.location, '/chats');
    });

    testWidgets('a link opened while signed out leads to login and back to the page after signing in', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await open(app, tester, '/chats');
      expect(app.location, '/login?from=%2Fchats');
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      await typeCode(tester, '042917');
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
    expect(button('התנתקות'), findsOneWidget);
  });
}
