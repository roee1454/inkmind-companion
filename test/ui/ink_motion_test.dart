import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';

Widget _app(Widget child, {TextDirection dir = TextDirection.rtl, bool reduced = false}) => MaterialApp(
  theme: AppTheme.light,
  home: MediaQuery(
    data: MediaQueryData(size: const Size(400, 800), disableAnimations: reduced),
    child: Directionality(textDirection: dir, child: Scaffold(body: child)),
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

  testWidgets('skeletons breathe together and the plate drifts off register', (tester) async {
    await tester.pumpWidget(_app(const Column(children: [AppSkeleton.line(), AppSkeleton.line()])));
    await tester.pump(const Duration(milliseconds: 300));
    final plates = tester.widgetList<Transform>(find.descendant(of: find.byType(AppSkeleton), matching: find.byType(Transform))).toList();
    expect(plates, hasLength(2));
    // They read the same wall clock when they start, so they sit at the same point of the breath.
    final a = plates[0].transform.getTranslation(), b = plates[1].transform.getTranslation();
    expect(a.x, moreOrLessEquals(b.x, epsilon: 0.1));
    expect(a.x, greaterThan(0));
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
