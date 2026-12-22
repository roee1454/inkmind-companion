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

  Future<TestApp> signIn(WidgetTester tester, {DisplayLook? look, Completer<void>? gate}) async {
    final app = TestApp(studio: FakeStudioRepository()..gate = gate);
    if (look != null) app.container.read(displayLookProvider).value = look;
    await app.pump(tester, size: const Size(390, 844));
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
}
