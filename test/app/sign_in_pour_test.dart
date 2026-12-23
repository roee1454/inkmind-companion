import 'dart:async';

import 'package:companion/app/display_look.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/finders.dart';
import '../support/test_app.dart';

/// Signing in, in the real app: the ink pours from the sign-in page into the navigation, over the wait for the server.
void main() {
  bool pouring(WidgetTester tester) => tester.state<InkPourState>(find.byType(InkPour)).running;

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var t = 0; t < ms; t += 16) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<TestApp> signIn(WidgetTester tester, {DisplayLook? look, Completer<void>? gate, Size size = const Size(390, 844)}) async {
    final app = TestApp(studio: FakeStudioRepository()..gate = gate);
    if (look != null) app.container.read(displayLookProvider).value = look;
    await app.pump(tester, size: size);
    expect(app.location, '/login');
    await tester.tap(googleButton('התחברות עם Google'));
    await wait(tester, 160);
    return app;
  }

  testWidgets('the ink pours over the way in and ends in the navigation', (tester) async {
    final app = await signIn(tester);
    expect(pouring(tester), isTrue);
    await wait(tester, 3200);
    expect(app.location, '/chats');
    expect(pouring(tester), isFalse);
    // Nothing is left over the app.
    await tester.tapAt(tester.getCenter(find.text('יומן')));
    await settle(tester);
    expect(app.location, '/calendar');
    expect(tester.takeException(), isNull);
  });

  testWidgets('it covers the wait for the server, and a long one ends on the loading screen', (tester) async {
    final gate = Completer<void>();
    final app = await signIn(tester, gate: gate);
    expect(app.location, startsWith('/splash'));
    expect(pouring(tester), isTrue);
    await wait(tester, 1700);
    expect(pouring(tester), isTrue);
    await wait(tester, 2600);
    expect(pouring(tester), isFalse);
    expect(find.byType(AppLoadingPage), findsOneWidget);
    gate.complete();
    await wait(tester, 800);
    expect(app.location, '/chats');
    expect(pouring(tester), isFalse);
  });

  testWidgets('in the other looks, and with less motion, the pages change as they do anywhere', (tester) async {
    for (final look in const [
      DisplayLook(signIn: InkLook.none),
      DisplayLook(signIn: InkLook.regular),
      DisplayLook(signIn: InkLook.gentle),
      DisplayLook(calm: CalmScope.everything),
    ]) {
      final app = await signIn(tester, look: look);
      expect(pouring(tester), isFalse);
      await wait(tester, 800);
      expect(app.location, '/chats');
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('on a computer', () {
    const window = Size(1440, 900);

    testWidgets('the ink is wiped aside into the side navigation, which stays', (tester) async {
      final app = await signIn(tester, size: window);
      expect(pouring(tester), isTrue);
      await wait(tester, 900);
      expect(app.location, '/home');
      expect(find.byType(SideNavigation), findsOneWidget);
      await wait(tester, 4000);
      expect(pouring(tester), isFalse);
      await tester.tap(find.descendant(of: find.byType(SideNavItem), matching: find.text('יומן')));
      await settle(tester);
      expect(app.location, '/calendar');
      expect(tester.takeException(), isNull);
    });

    testWidgets('the gentle look lifts the ink out of the window, and waits for the next page', (tester) async {
      final gate = Completer<void>();
      final app = await signIn(tester, look: const DisplayLook(signIn: InkLook.gentle), size: window, gate: gate);
      expect(pouring(tester), isTrue);
      await wait(tester, 600);
      expect(pouring(tester), isTrue);
      gate.complete();
      await wait(tester, 1400);
      expect(app.location, '/home');
      expect(pouring(tester), isFalse);
      await wait(tester, 800);
      expect(tester.takeException(), isNull);
    });

    testWidgets('with the plain navigation the gentle look changes pages as anywhere', (tester) async {
      await signIn(tester, look: const DisplayLook(signIn: InkLook.gentle, navigation: NavLook.plain), size: window);
      expect(pouring(tester), isFalse);
    });
  });
}
