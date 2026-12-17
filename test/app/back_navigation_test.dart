import 'package:companion/app/app_router.dart';
import 'package:companion/theme/app_motion.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fakes.dart';
import '../support/finders.dart';
import '../support/test_app.dart';

/// Back always returns to where you came from: tabs switch, pages opened from another page stack on top of it.
void main() {
  Future<(TestApp, GoRouter)> signedIn(WidgetTester tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'));
    await app.pump(tester, size: const Size(390, 844));
    return (app, app.container.read(routerProvider));
  }

  Future<void> next(WidgetTester tester) => tester.pump(const Duration(milliseconds: 400)).then((_) => settle(tester));

  testWidgets('a page opened from a card goes back to the card, then to the list', (tester) async {
    final (_, router) = await signedIn(tester);
    router.go('/customers');
    await next(tester);
    router.push('/customers/u-1');
    await next(tester);
    router.push('/chats/c1');
    await next(tester);
    router.push('/projects/p-1');
    await next(tester);
    expect(topLocation(router).path, '/projects/p-1');
    for (final expected in ['/chats/c1', '/customers/u-1', '/customers']) {
      router.pop();
      await next(tester);
      expect(topLocation(router).path, expected);
    }
    expect(router.canPop(), isFalse, reason: 'the list is the bottom of the stack');
  });

  testWidgets('a link opened from outside has the list under it, so back does not leave the app', (tester) async {
    final (_, router) = await signedIn(tester);
    router.go('/customers/u-1');
    await next(tester);
    expect(router.canPop(), isTrue);
    router.pop();
    await next(tester);
    expect(topLocation(router).path, '/customers');
  });

  testWidgets('switching tabs does not stack pages', (tester) async {
    final (_, router) = await signedIn(tester);
    router.go('/calendar');
    await next(tester);
    router.go('/customers');
    await next(tester);
    expect(router.canPop(), isFalse);
  });

  testWidgets('every tab fades the same way and keeps its own page alive', (tester) async {
    await signedIn(tester);
    final fades = tester.widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity)).where((o) => o.duration == AppMotion.tab);
    expect(fades.where((o) => o.opacity == 1), hasLength(1), reason: 'one tab is in front');
    expect(fades.where((o) => o.opacity == 0), hasLength(2), reason: 'the other tab and More wait behind it');
  });

  testWidgets('tapping a tab shows its page and hides the one it replaces', (tester) async {
    await signedIn(tester);
    for (final label in ['יומן', 'שיחות']) {
      await tester.tap(find.descendant(of: find.byType(AppBottomNav), matching: find.text(label)).first);
      await next(tester);
      // The fade-out of the page that left must finish: a frozen one would stay painted over the new page.
      final painted = tester.renderObjectList<RenderAnimatedOpacity>(find.byType(AnimatedOpacity)).where((r) => r.opacity.value > 0);
      expect(painted, hasLength(1), reason: 'only $label is painted after it opens');
    }
  });

  testWidgets('the page transition is one builder on every platform', (tester) async {
    final builders = AppMotion.pageTransitions.builders;
    expect(builders.values.map((b) => b.runtimeType).toSet(), {AppPageTransitionsBuilder});
    expect(builders.keys.toSet(), TargetPlatform.values.toSet());
  });

  testWidgets('a phone slides a page in from the end edge, a computer only fades it with a small rise', (tester) async {
    Future<Widget> built(Size size) async {
      late Widget out;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: MediaQueryData(size: size),
          child: Builder(builder: (context) {
            final route = PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox());
            out = const AppPageTransitionsBuilder().buildTransitions<void>(
              route, context, const AlwaysStoppedAnimation(0.3), const AlwaysStoppedAnimation(0), const SizedBox(),
            );
            return out;
          }),
        ),
      ));
      return out;
    }

    final phone = await built(const Size(390, 844));
    expect(find.byType(SlideTransition), findsNWidgets(2));
    expect(find.byType(FadeTransition), findsNothing);
    expect(phone, isA<SlideTransition>());
    final wide = await built(const Size(1280, 800));
    expect(find.byType(FadeTransition), findsOneWidget);
    expect(find.byType(SlideTransition), findsOneWidget);
  });
}
