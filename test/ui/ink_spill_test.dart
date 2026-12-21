import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/brand/ink_badge.dart';
import 'package:companion/ui/motion/ink_spill.dart';
import 'package:companion/ui/ui.dart';

void main() {
  test('a blob has the outline the opening video draws from the same numbers', () {
    // Measured from the video's own engine: the box round the outline's points (the blot and the splash of the badge
    // at rest), which is what getBounds reports.
    final blot = InkBlob(359, 779, 322, 23, points: 60, rough: 0.028, spikes: 5, spikeLength: 0.1).path().getBounds();
    expect(blot.left, moreOrLessEquals(32.2, epsilon: 0.15));
    expect(blot.top, moreOrLessEquals(416.4, epsilon: 0.15));
    expect(blot.right, moreOrLessEquals(700.6, epsilon: 0.15));
    expect(blot.bottom, moreOrLessEquals(1124.7, epsilon: 0.15));
    final splash = InkBlob(380, 802, 338, 11, points: 52, rough: 0.06, spikes: 8, spikeLength: 0.2).path().getBounds();
    expect(splash.left, moreOrLessEquals(24.2, epsilon: 0.15));
    expect(splash.top, moreOrLessEquals(407.7, epsilon: 0.15));
    expect(splash.right, moreOrLessEquals(782.2, epsilon: 0.15));
    expect(splash.bottom, moreOrLessEquals(1197.5, epsilon: 0.15));
  });

  test('a blob breathes around its resting outline and moves with its shift', () {
    final blob = InkBlob(0, 0, 100, 7);
    final rest = blob.path().getBounds();
    final alive = blob.path(time: 3, wobble: 0.03).getBounds();
    expect((alive.width - rest.width).abs(), inInclusiveRange(0.01, 12));
    final moved = blob.path(shift: const Offset(9, 0)).getBounds();
    expect(moved.left, moreOrLessEquals(rest.left + 9, epsilon: 0.001));
  });

  test('a drip hangs from its point to its length, and a drip of no length is nothing', () {
    final b = inkDrip(50, 100, 40, 10).getBounds();
    expect(b.top, 98);
    expect(b.bottom, moreOrLessEquals(140, epsilon: 0.01));
    expect(b.center.dx, moreOrLessEquals(50, epsilon: 0.01));
    expect(inkDrip(50, 100, 0, 10).getBounds().isEmpty, isTrue);
    // Too short for a neck and a bulb: still a closed tongue of ink.
    expect(inkDrip(50, 100, 6, 10).getBounds().bottom, moreOrLessEquals(106, epsilon: 0.01));
  });

  test('a drip grows heavy, lets a drop go and comes back to rest', () {
    expect(inkDripCycle(0).$1, 1);
    expect(inkDripCycle(0).$2, isNull);
    expect(inkDripCycle(0.5).$1, greaterThan(1.4));
    final (length, drop) = inkDripCycle(0.99);
    expect(length, moreOrLessEquals(1, epsilon: 0.05));
    expect(drop, greaterThan(0.9));
  });

  testWidgets('the loading screen shows the ink badge still at first, alive a moment later, and its words clear of the ink', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const AppLoader()));
    await tester.pump();
    InkBadge badge() => tester.widget<InkBadge>(find.byType(InkBadge));
    expect(badge().life, 0, reason: 'the first frame is the last frame of the opening video');
    expect(badge().ground, AppTheme.light.scaffoldBackgroundColor);
    await tester.pump(const Duration(seconds: 2));
    expect(badge().life, 1);
    final centre = tester.getCenter(find.byType(InkBadge)).dy;
    final words = tester.getTopLeft(find.text('טוענים את הסטודיו')).dy;
    expect(words, greaterThan(centre + InkBadge.reachBelow * badge().scale));
  });

  testWidgets('when the app is ready the ink comes to rest', (tester) async {
    Widget loader(bool settle) => MaterialApp(theme: AppTheme.light, home: AppLoader(settle: settle));
    await tester.pumpWidget(loader(false));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.widget<InkBadge>(find.byType(InkBadge)).life, 1);
    await tester.pumpWidget(loader(true));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<InkBadge>(find.byType(InkBadge)).life, moreOrLessEquals(0, epsilon: 0.01));
  });

  testWidgets('with less motion asked for, the badge stands still', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const MediaQuery(data: MediaQueryData(disableAnimations: true), child: AppLoader()),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(tester.widget<InkBadge>(find.byType(InkBadge)).life, 0);
  });

  testWidgets('on the brand panel the words start under the logo\'s longest drip', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const Row(children: [BrandPanel()])));
    final logo = tester.getBottomLeft(find.byType(LogoMark)).dy;
    final words = tester.getTopLeft(find.text('כל הסטודיו במקום אחד')).dy;
    expect(words, greaterThanOrEqualTo(logo + 280 * LogoMark.spillBelow));
  });
}
