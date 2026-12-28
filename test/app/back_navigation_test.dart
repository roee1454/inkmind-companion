import 'package:companion/app/app_router.dart';
import 'package:companion/theme/app_motion.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets('every tab keeps its own page alive, one in front', (tester) async {
    await signedIn(tester);
    final branches = tester.widgetList<Offstage>(find.byKey(const ValueKey('tab-branch'))).toList();
    expect(branches.where((o) => !o.offstage), hasLength(1), reason: 'one tab is in front');
    expect(branches.where((o) => o.offstage), hasLength(3), reason: 'the other two tabs and More wait behind it');
  });

  testWidgets('tapping a tab slides its page in and hides the one it replaces', (tester) async {
    await signedIn(tester);
    for (final label in ['יומן', 'שיחות']) {
      await tester.tap(find.descendant(of: find.byType(AppBottomNav), matching: find.text(label)).first);
      await tester.pump(const Duration(milliseconds: 100));
      final moving = tester.widgetList<Offstage>(find.byKey(const ValueKey('tab-branch'))).where((o) => !o.offstage);
      expect(moving, hasLength(2), reason: 'both pages are on screen while sliding');
      await next(tester);
      final left = tester.widgetList<Offstage>(find.byKey(const ValueKey('tab-branch'))).where((o) => !o.offstage);
      expect(left, hasLength(1), reason: 'only $label is painted after it opens');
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
    expect(phone, isA<SlideTransition>());
    await built(const Size(1280, 800));
    expect(find.byType(FadeTransition), findsOneWidget);
    expect(find.byType(SlideTransition), findsOneWidget);
  });

  testWidgets('a step the browser took shows and hides pages from the first frame', (tester) async {
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: nav,
      theme: ThemeData(
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {for (final p in TargetPlatform.values) p: AppPageTransitionsBuilder(browserMoving: () => true)},
        ),
      ),
      home: const Text('list'),
    ));
    double opacity(String page) => tester
        .widgetList<FadeTransition>(find.ancestor(of: find.text(page), matching: find.byType(FadeTransition)))
        .fold(1, (o, f) => o * f.opacity.value);

    nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Text('chat')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(opacity('chat'), 1);
    await tester.pumpAndSettle();

    nav.currentState!.pop();
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      expect(opacity('chat'), 0, reason: 'the closed page never flashes back');
      expect(opacity('list'), 1);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(find.text('chat'), findsNothing);
  });
}
