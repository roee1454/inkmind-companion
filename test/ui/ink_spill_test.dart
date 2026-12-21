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

  test('a drip flows out of the edge it hangs from: wider at the edge than at its drop, more so when longer', () {
    // A long drip: 10 wide at its drop, with fillets of 5.5 on each side of a slightly narrower start.
    final long = inkDrip(50, 100, 60, 10).getBounds();
    expect(long.width, inInclusiveRange(17, 20));
    expect(long.center.dx, moreOrLessEquals(50, epsilon: 0.01));
    // A short one has room for a smaller fillet only, and one too short for any just bulges.
    final short = inkDrip(50, 100, 8, 10).getBounds();
    expect(short.width, lessThan(long.width));
    expect(inkDrip(50, 100, 3, 10).getBounds().width, lessThanOrEqualTo(10.01));
    // With no flow the drip carries on from a line of its own width.
    expect(inkDrip(50, 100, 60, 10, flow: 0).getBounds().width, lessThanOrEqualTo(10.01));
  });

  test('a long drip narrows into a neck, a short one does not', () {
    final long = InkDripSize(60, 10), short = InkDripSize(8, 10);
    expect(long.drop, 5);
    expect(long.neck, moreOrLessEquals(3.6, epsilon: 0.01));
    expect(long.start, inExclusiveRange(long.neck, long.drop));
    expect(short.neck, short.drop);
    expect(short.necked, 0);
  });

  test('on a slope the ink comes down the slope into the drip', () {
    // The edge falls to the right: the left fillet starts higher than the right one.
    final b = inkDrip(50, 100, 60, 10, slope: 0.4, root: 0).getBounds();
    final level = inkDrip(50, 100, 60, 10, root: 0).getBounds();
    expect(b.top, lessThan(level.top - 2));
    expect(b.bottom, moreOrLessEquals(160, epsilon: 0.01));
  });

  test('a drip from a disc leaves the disc on its edge', () {
    const centre = Offset(12, 10.8);
    final drip = inkDripOffDisc(centre, 8.5, 8.6, 22.4, 2.2);
    final b = drip.getBounds();
    expect(b.bottom, moreOrLessEquals(22.4, epsilon: 0.01));
    // Its top is inside the disc, and it is wider up there than its drop.
    expect(b.top, lessThan(10.8 + 8.5));
    expect(b.width, greaterThan(2.2 * 1.5));
    expect(inkDripOffDisc(centre, 8.5, 8.6, 18.6, 2.2).getBounds().isEmpty, isTrue, reason: 'no length yet');
  });

  test('a drip fitted to a blob stays joined to it while the blob breathes', () {
    final blob = InkBlob(359, 779, 322, 23, points: 60, rough: 0.028, spikes: 5, spikeLength: 0.1);
    for (final time in [0.0, 1.3, 2.9]) {
      final outline = blob.outline(time: time, wobble: 0.0126);
      final shape = blob.path(time: time, wobble: 0.0126);
      final drip = inkDripOffEdge(outline, 300, 1218, 34);
      final b = drip.getBounds();
      expect(b.bottom, moreOrLessEquals(1218, epsilon: 0.01));
      expect(b.width, greaterThan(34 * 1.5), reason: 'it flows out of the edge on both sides');
      // Nothing of the drip floats free: together with the blob it is still one piece.
      final both = Path.combine(PathOperation.union, shape, drip);
      expect(both.computeMetrics().length, 1);
    }
    expect(inkDripOffEdge(blob.outline(), 5000, 1218, 34).getBounds().isEmpty, isTrue, reason: 'no edge there');
  });

  test('the outline of a blob follows its path', () {
    final blob = InkBlob(0, 0, 100, 7);
    final box = blob.path().getBounds().inflate(0.01);
    final points = blob.outline();
    expect(points.length, 44 * 5);
    expect(points.every(box.contains), isTrue);
  });

  test('a falling drop is pointed at the top and round below', () {
    final b = inkDrop(10, 20, 4).getBounds();
    expect(b.bottom, moreOrLessEquals(24, epsilon: 0.01));
    expect(b.top, moreOrLessEquals(20 - 4 * 2.1, epsilon: 0.01));
    expect(b.width, moreOrLessEquals(8, epsilon: 0.01));
    expect(inkDrop(10, 20, 0).getBounds().isEmpty, isTrue);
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

  group('the ink curtain', () {
    Future<void> pump(WidgetTester tester, Size size, {bool still = false}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: MediaQueryData(size: size, disableAnimations: still),
            child: const Align(
              alignment: Alignment.topCenter,
              child: InkCurtainEdge(ink: Color(0xFF0A1F4D), splash: Color(0xFF6FBEF4)),
            ),
          ),
        ),
      );
    }

    testWidgets('spans the window on a phone and on a computer, and its drips come to rest', (tester) async {
      for (final size in const [Size(320, 568), Size(390, 844), Size(1440, 900)]) {
        await pump(tester, size);
        expect(tester.getSize(find.byType(InkCurtainEdge)), Size(size.width, InkCurtainEdge.height));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('with less motion asked for, the drips are simply there', (tester) async {
      await pump(tester, const Size(390, 844), still: true);
      expect(tester.hasRunningAnimations, isFalse);
    });

    test('text that keeps clear of the sides misses the long drips', () {
      // The long drips hang 26 and 28 from the sides and are at most 16 wide.
      expect(InkCurtainEdge.sideClear, greaterThanOrEqualTo(28 + 8));
    });
  });
}
