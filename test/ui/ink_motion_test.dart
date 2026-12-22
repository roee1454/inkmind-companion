import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';

Widget _app(Widget child, {TextDirection dir = TextDirection.rtl, bool reduced = false, InkLook look = InkLook.lively}) => MaterialApp(
  theme: AppTheme.light,
  home: MediaQuery(
    data: MediaQueryData(size: const Size(400, 800), disableAnimations: reduced),
    child: DisplayScope(
      look: DisplayLook(components: look),
      child: Directionality(textDirection: dir, child: Scaffold(body: child)),
    ),
  ),
);

void main() {
  testWidgets('the spinner is the squiggle, and it runs', (tester) async {
    await tester.pumpWidget(_app(const Center(child: AppSpinner(size: SpinnerSize.medium))));
    expect(find.byType(InkSquiggle), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.getSize(find.byType(InkSquiggle)).width, SpinnerSize.medium.dimension);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('a squiggle drawn by a fraction holds still', (tester) async {
    await tester.pumpWidget(_app(const Center(child: InkSquiggle(drawn: 0.5))));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the check writes itself and settles', (tester) async {
    await tester.pumpWidget(_app(const Center(child: InkCheck(size: 32))));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  test('the spring settles on 1 and overshoots a little, like the app\'s balanced feel', () {
    expect(inkSpring(0), 0);
    expect(inkSpring(2), moreOrLessEquals(1, epsilon: 1e-3));
    final peak = [for (var i = 1; i < 100; i++) inkSpring(i / 100)].reduce((a, b) => a > b ? a : b);
    expect(peak, greaterThan(1));
    expect(peak, lessThan(1.05));
  });

  testWidgets('a button that is done shows the ink check before its label', (tester) async {
    await tester.pumpWidget(_app(Center(child: AppButton(label: 'התשלום נרשם', done: true, onPressed: () {}))));
    expect(find.byType(InkCheck), findsOneWidget);
    expect(find.text('התשלום נרשם'), findsOneWidget);
  });

  testWidgets('a toast for a finished action writes its check; a plain one does not', (tester) async {
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Column(
        children: [
          TextButton(onPressed: () => AppToast.show(context, 'הסשן נסגר', done: true), child: const Text('done')),
          TextButton(onPressed: () => AppToast.show(context, 'נשמר'), child: const Text('plain')),
        ],
      ),
    )));
    await tester.tap(find.text('done'));
    await tester.pump();
    expect(find.byType(InkCheck), findsOneWidget);
    await tester.tap(find.text('plain'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('נשמר'), findsOneWidget);
    expect(find.descendant(of: find.ancestor(of: find.text('נשמר'), matching: find.byType(Row)).first, matching: find.byType(InkCheck)), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  InkSkeletonPainter skeletonInk(WidgetTester tester, Finder skeleton) =>
      tester.widget<CustomPaint>(find.descendant(of: skeleton, matching: find.byType(CustomPaint))).painter! as InkSkeletonPainter;

  testWidgets('skeletons breathe together: the paint slips out from under them and their drips run', (tester) async {
    await tester.pumpWidget(_app(const Column(children: [AppSkeleton.line(), AppSkeleton.line()])));
    await tester.pump(const Duration(milliseconds: 300));
    final a = skeletonInk(tester, find.byType(AppSkeleton).first), b = skeletonInk(tester, find.byType(AppSkeleton).last);
    // They read the same wall clock when they start, so they sit at the same point of the breath.
    expect(a.slip, moreOrLessEquals(b.slip, epsilon: 0.1));
    expect(a.grown, moreOrLessEquals(b.grown, epsilon: 0.05));
    // Over a whole breath the paint goes from in register to fully slipped out, and the drips with it.
    final slips = <double>[], runs = <double>[];
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final p = skeletonInk(tester, find.byType(AppSkeleton).first);
      slips.add(p.slip);
      runs.add(p.grown);
    }
    expect(slips.reduce((x, y) => x < y ? x : y), lessThan(0.3));
    expect(slips.reduce((x, y) => x > y ? x : y), greaterThan(AppSkeleton.drift - 0.3));
    expect(runs.reduce((x, y) => x > y ? x : y), greaterThan(0.9));
  });

  testWidgets('with less motion asked for a skeleton only fades', (tester) async {
    await tester.pumpWidget(_app(const AppSkeleton.line(), reduced: true));
    final first = skeletonInk(tester, find.byType(AppSkeleton));
    await tester.pump(const Duration(milliseconds: 700));
    final later = skeletonInk(tester, find.byType(AppSkeleton));
    expect(first.slip, 0);
    expect(later.slip, 0);
    expect(later.grown, first.grown);
  });

  testWidgets('a skeleton with no width fills its parent, also where the parent does not stretch it', (tester) async {
    await tester.pumpWidget(_app(const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [AppSkeleton.block(height: 96), AppSkeleton.line(width: 120)],
    )));
    expect(tester.getSize(find.byType(AppSkeleton).first), const Size(800, 96));
    expect(tester.getSize(find.byType(AppSkeleton).last), const Size(120, 14));
  });

  test('a skeleton drips by its shape: a block heavily, a line finely, a stub not at all', () {
    final block = InkSkeletonPainter.dripsFor(const Size(300, 96));
    final line = InkSkeletonPainter.dripsFor(const Size(200, 14));
    expect(block, hasLength(2));
    expect(line, hasLength(2));
    expect(block.first.$2, greaterThan(line.first.$2), reason: 'a block\'s drips are wider');
    expect(InkSkeletonPainter.dripsFor(const Size(100, 14)), hasLength(1));
    expect(InkSkeletonPainter.dripsFor(const Size(40, 14)), isEmpty);
    for (final (x, width, _, _) in [...block, ...line]) {
      expect(x - width, greaterThan(0));
    }
  });

  InkDotsPainter dotsInk(WidgetTester tester) =>
      tester.widget<CustomPaint>(find.descendant(of: find.byType(AppDots), matching: find.byType(CustomPaint))).painter! as InkDotsPainter;

  testWidgets('the working dots drip in turn, from the side the text starts on', (tester) async {
    await tester.pumpWidget(_app(const Center(child: AppDots(size: 10))));
    expect(tester.getSize(find.byType(AppDots)), const Size(10 * 3 + Space.xs * 2, 10));
    expect(dotsInk(tester).rtl, isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    final phase = dotsInk(tester).phase!;
    expect(phase, greaterThan(0));
    // The second drop is the same round as the first, a beat behind it.
    expect(InkDotsPainter.drip(0.3).$1, greaterThan(InkDotsPainter.drip(0.3 - 0.16).$1));
  });

  testWidgets('the working dots stand still when told to, or with less motion asked for', (tester) async {
    await tester.pumpWidget(_app(const Center(child: AppDots(animate: false))));
    expect(dotsInk(tester).phase, isNull);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(_app(const Center(child: AppDots(key: ValueKey('again'))), reduced: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(dotsInk(tester).phase, isNull);
  });

  test('a working dot swells into a drip, lets a drop go and springs back', () {
    expect(InkDotsPainter.drip(0).$1, 0);
    expect(InkDotsPainter.drip(0.3).$1, moreOrLessEquals(1, epsilon: 0.01));
    expect(InkDotsPainter.drip(0.3).$2, isNull);
    expect(InkDotsPainter.drip(0.5).$2, inInclusiveRange(0.2, 0.5));
    expect(InkDotsPainter.drip(0.95).$1, moreOrLessEquals(0, epsilon: 0.05));
    expect(InkDotsPainter.drip(0.95).$2, isNull);
  });

  testWidgets('the progress bar fills its width from the side the text starts on', (tester) async {
    Widget bar(TextDirection dir) => _app(const Center(child: SizedBox(width: 200, child: AppProgressBar(value: 0.5, thick: true))), dir: dir, look: InkLook.regular);
    InkBarPainter ink() =>
        tester.widget<CustomPaint>(find.descendant(of: find.byType(AppProgressBar), matching: find.byType(CustomPaint))).painter! as InkBarPainter;
    await tester.pumpWidget(bar(TextDirection.rtl));
    expect(tester.getSize(find.byType(AppProgressBar)), const Size(200, 8));
    expect(ink().rtl, isTrue);
    expect(ink().value, 0.5);
    await tester.pumpWidget(bar(TextDirection.ltr));
    expect(ink().rtl, isFalse);
  });

  test('ink drips from the progress bar only where it has passed', () {
    final marks = InkBarPainter.drips.map((d) => d.$1).toList();
    expect(marks, orderedEquals([...marks]..sort()));
    expect(marks.first, greaterThan(0.1));
    expect(marks.last, lessThan(0.95));
  });

  testWidgets('the selected tab\'s plate comes from the side of the tab selected before, and settles in register', (tester) async {
    Widget bar(int selected) => _app(
      Align(
        alignment: Alignment.bottomCenter,
        child: AppBottomNav(
          items: [
            for (final (g, l) in [(AppGlyph.chat, 'שיחות'), (AppGlyph.calendar, 'יומן'), (AppGlyph.projects, 'פרויקטים')])
              AppNavItem(icon: g, label: l),
          ],
          index: selected,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpWidget(bar(0));
    await tester.pumpWidget(bar(2));
    await tester.pump(const Duration(milliseconds: 40));
    AppGlyphIcon icon(AppGlyph g) => tester.widget<AppGlyphIcon>(
      find.descendant(of: find.byType(InkNavGlyph), matching: find.byWidgetPredicate((w) => w is AppGlyphIcon && w.glyph == g)),
    );
    // In Hebrew tab 0 sits to the right of tab 2, so the plate starts to the right of its place.
    expect(icon(AppGlyph.projects).tintOffset!.dx, greaterThan(AppGlyphIcon.tintRest.dx));
    await tester.pump(InkNavGlyph.duration);
    expect(icon(AppGlyph.projects).tintOffset, AppGlyphIcon.tintRest);
    expect(icon(AppGlyph.projects).tintOpacity, 1);
    expect(icon(AppGlyph.chat).tintOpacity, 0);
  });

  testWidgets('the sync strip runs the squiggle, then writes a check and folds away', (tester) async {
    Widget strip(bool syncing) => _app(Column(children: [AppSyncStrip(syncing: syncing, label: 'מסנכרן', doneLabel: 'מעודכן')]));
    await tester.pumpWidget(strip(false));
    expect(find.text('מסנכרן'), findsNothing);
    await tester.pumpWidget(strip(true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('מסנכרן'), findsOneWidget);
    expect(find.byType(InkSquiggle), findsOneWidget);
    await tester.pumpWidget(strip(false));
    await tester.pump();
    expect(find.text('מעודכן'), findsOneWidget);
    expect(find.byType(InkCheck), findsOneWidget);
    await tester.pump(AppSyncStrip.hold);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('מעודכן'), findsNothing);
  });

  group('pull to refresh', () {
    Future<int> pull(WidgetTester tester, double distance) async {
      var calls = 0;
      await tester.pumpWidget(_app(AppRefresh(
        onRefresh: () async {
          calls++;
          await Future<void>.delayed(const Duration(milliseconds: 500));
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [for (var i = 0; i < 30; i++) SizedBox(height: 60, child: Text('row $i'))],
        ),
      )));
      final gesture = await tester.startGesture(tester.getCenter(find.text('row 1')));
      for (var moved = 0.0; moved < distance; moved += 10) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
      }
      await gesture.up();
      await tester.pump();
      return calls;
    }

    testWidgets('a full pull writes the line, then refreshes with the squiggle running', (tester) async {
      expect(await pull(tester, 300), 1);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(InkSquiggle), findsOneWidget);
      expect(tester.widget<InkSquiggle>(find.byType(InkSquiggle)).drawn, isNull);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(InkSquiggle), findsNothing);
    });

    testWidgets('a short pull draws part of the line and does not refresh', (tester) async {
      expect(await pull(tester, 30), 0);
      await tester.pumpAndSettle();
      expect(find.byType(InkSquiggle), findsNothing);
    });
  });
}
