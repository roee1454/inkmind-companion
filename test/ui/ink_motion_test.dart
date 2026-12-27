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
  testWidgets('the spinner is a ring of ink, and it turns', (tester) async {
    await tester.pumpWidget(_app(const Center(child: AppSpinner(size: SpinnerSize.medium))));
    expect(find.byType(InkRing), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.getSize(find.byType(InkRing)).width, SpinnerSize.medium.dimension);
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

  InkRingPainter ringInk(WidgetTester tester, Finder ring) =>
      tester.widget<CustomPaint>(find.descendant(of: ring, matching: find.byType(CustomPaint))).painter! as InkRingPainter;

  testWidgets('two rings on a page turn together, also when one came later', (tester) async {
    await tester.pumpWidget(_app(const Column(children: [InkRing(size: 40, stroke: 4, ink: Color(0xFF0A1F4D), track: Color(0xFFD6EBFA))])));
    final started = DateTime.now();
    await tester.pumpWidget(_app(const Column(children: [
      InkRing(size: 40, stroke: 4, ink: Color(0xFF0A1F4D), track: Color(0xFFD6EBFA)),
      InkRing(size: 24, stroke: 3, ink: Color(0xFF0A1F4D), track: Color(0xFFD6EBFA)),
    ])));
    final gap = (ringInk(tester, find.byType(InkRing).first).clock.value - ringInk(tester, find.byType(InkRing).last).clock.value).abs();
    // They start from the wall clock; only the time this test itself took stands between them.
    final late = DateTime.now().difference(started).inMilliseconds / InkRing.period.inMilliseconds + 0.05;
    expect(gap < late || gap > 1 - late, isTrue);
  });

  testWidgets('with less motion asked for the ring stands still and breathes', (tester) async {
    await tester.pumpWidget(_app(const Center(child: AppSpinner()), reduced: true));
    expect(ringInk(tester, find.byType(InkRing)).still, isTrue);
  });

  test('the stroke of the ring stays inside its own size', () {
    const stroke = 4.0, radius = (40 - stroke * InkRingPainter.head) / 2;
    final box = InkRingPainter.strokeOf(radius, stroke).getBounds();
    expect(box.longestSide, lessThanOrEqualTo(40.01));
  });

  testWidgets('a page that loads shows one spinner, and only after a moment', (tester) async {
    await tester.pumpWidget(_app(const AppLoading()));
    double shown() => tester.widget<Opacity>(find.descendant(of: find.byType(AppLoading), matching: find.byType(Opacity))).opacity;
    await tester.pump(const Duration(milliseconds: 150));
    expect(shown(), 0);
    await tester.pump(const Duration(milliseconds: 400));
    expect(shown(), 1);
    expect(tester.widget<AppSpinner>(find.byType(AppSpinner)).size, SpinnerSize.medium);
    expect(find.bySemanticsLabel('טוען'), findsOneWidget);
  });

  testWidgets('a part that loads keeps the room of what will come, also in a list', (tester) async {
    await tester.pumpWidget(_app(ListView(children: const [AppLoading.part(height: 140), AppLoading()])));
    expect(tester.getSize(find.byType(AppLoading).first).height, 140);
    expect(tester.takeException(), isNull);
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
