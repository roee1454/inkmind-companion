import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light, bool reduced = false, Size size = const Size(390, 844)}) => MediaQuery(
  data: MediaQueryData(size: size, disableAnimations: reduced),
  child: MaterialApp(
    theme: brightness == Brightness.light ? AppTheme.light : AppTheme.dark,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  ),
);

Iterable<T> _painters<T extends CustomPainter>(WidgetTester tester, Type within) sync* {
  for (final p in tester.widgetList<CustomPaint>(find.descendant(of: find.byType(within), matching: find.byType(CustomPaint)))) {
    if (p.painter is T) yield p.painter! as T;
    if (p.foregroundPainter is T) yield p.foregroundPainter! as T;
  }
}

/// The drips of a top bar hang over the page, so they live in the overlay, outside the bar.
InkLineDripsPainter _drips(WidgetTester tester) =>
    tester.widgetList<CustomPaint>(find.byType(CustomPaint)).map((p) => p.painter).whereType<InkLineDripsPainter>().single;

const _tabs = [AppTabData('הכל'), AppTabData('בוט'), AppTabData('צוות'), AppTabData('סגורות')];

void main() {
  group('the ink line', () {
    test('rests inside the band it takes of its bar, ink above paint', () {
      for (var x = 0.0; x < 2000; x += 1) {
        expect(InkLine.inkEdge(x), inInclusiveRange(InkLine.weight - 1, InkLine.weight + 1), reason: 'ink at $x');
        expect(InkLine.paintEdge(x), lessThanOrEqualTo(InkLine.band), reason: 'paint at $x');
        expect(InkLine.paintEdge(x) - InkLine.inkEdge(x), greaterThan(0.4), reason: 'paint shows under the ink at $x');
      }
    });

    test('the drips are drawn back while the gathered ink is stretched, and whole at rest', () {
      expect(InkLine.dripFor(60, 60), 1);
      expect(InkLine.dripFor(66, 60), inExclusiveRange(0, 1));
      expect(InkLine.dripFor(90, 60), 0);
    });
  });

  group('the top bar', () {
    Widget bar(ValueNotifier<int> index) => Align(
      alignment: Alignment.topCenter,
      child: ValueListenableBuilder<int>(
        valueListenable: index,
        builder: (_, i, _) => AppTopBar(title: 'שיחות', tabs: _tabs, index: i, onChanged: (v) => index.value = v),
      ),
    );

    testWidgets('its lower edge is the ink line, and the ink gathers under the chosen filter', (tester) async {
      final index = ValueNotifier(0);
      await tester.pumpWidget(_app(bar(index)));
      expect(_painters<InkLinePainter>(tester, AppTopBar).single.hangs, isFalse);
      expect(_painters<InkGatherPainter>(tester, AppTopBar).single.centre, closeTo(tester.getCenter(find.text('הכל')).dx, 1));

      index.value = 2;
      await tester.pumpAndSettle();
      expect(_painters<InkGatherPainter>(tester, AppTopBar).single.centre, closeTo(tester.getCenter(find.text('צוות')).dx, 1));
      expect(_drips(tester).gather.value.centre, closeTo(tester.getCenter(find.text('צוות')).dx, 1), reason: 'the drips follow');
      expect(_drips(tester).gather.value.drip, 1, reason: 'whole again once the ink is still');
    });

    testWidgets('the bar is as tall as it was: the line lies inside it', (tester) async {
      await tester.pumpWidget(_app(bar(ValueNotifier(0))));
      expect(tester.getSize(find.byType(AppTopBar)).height, AppTopBar.height + AppTopBar.tabsHeight);
    });

    testWidgets('without filters the ink gathers under the screen name, after the back arrow when there is one', (tester) async {
      Widget page({VoidCallback? onBack}) => _app(
        Align(
          alignment: Alignment.topCenter,
          child: AppTopBar(tabs: const [AppTabData('הגדרות')], index: 0, onChanged: (_) {}, onBack: onBack),
        ),
      );
      await tester.pumpWidget(page());
      final name = tester.getRect(find.text('הגדרות'));
      final plain = _painters<InkGatherPainter>(tester, AppTopBar).single.centre;
      expect(plain, inInclusiveRange(name.left, name.right));
      expect(_drips(tester).gather.value.drip, 1);

      await tester.pumpWidget(page(onBack: () {}));
      await tester.pump();
      final moved = tester.getRect(find.text('הגדרות'));
      expect(_painters<InkGatherPainter>(tester, AppTopBar).single.centre, inInclusiveRange(moved.left, moved.right));
      expect(find.bySemanticsLabel('חזרה'), findsOneWidget, reason: 'the back arrow is still its own button for a screen reader');
    });

    testWidgets('in the dark the ink is light, as the icons are', (tester) async {
      await tester.pumpWidget(_app(bar(ValueNotifier(0)), brightness: Brightness.dark));
      final line = _painters<InkLinePainter>(tester, AppTopBar).single;
      expect(line.ink.computeLuminance(), greaterThan(0.6));
      expect(line.splash, AppGlyphIcon.splashFor(line.ink));
    });

    testWidgets('the drips keep their place in the overlay when the bar is rebuilt in another shape and then moved', (tester) async {
      final key = GlobalKey();
      Widget page({double? maxWidth, bool moved = false}) {
        final bar = AppTopBar(key: key, title: 'יומן', tabs: _tabs, index: 0, onChanged: (_) {}, maxWidth: maxWidth);
        return _app(Align(alignment: Alignment.topCenter, child: moved ? Padding(padding: EdgeInsets.zero, child: bar) : bar));
      }

      await tester.pumpWidget(page());
      // A wider screen wraps the bar's rows anew, and the page is then carried to another place in the tree.
      await tester.pumpWidget(page(maxWidth: 600));
      await tester.pumpWidget(page(maxWidth: 600, moved: true));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_drips(tester).gather.value.drip, 1);
    });

    testWidgets('it can stand where there is no overlay: the line is drawn, the drips are left out', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Theme(
            data: AppTheme.light,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Align(
                alignment: Alignment.topCenter,
                child: AppTopBar(title: 'שיחות', tabs: _tabs, index: 0, onChanged: (_) {}),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_painters<InkLinePainter>(tester, AppTopBar), hasLength(1));
      expect(tester.widgetList<CustomPaint>(find.byType(CustomPaint)).map((p) => p.painter).whereType<InkLineDripsPainter>(), isEmpty);
    });
  });

  group('the bottom bar', () {
    const items = [
      AppNavItem(icon: AppIcons.chat, label: 'שיחות'),
      AppNavItem(icon: AppIcons.calendar, label: 'יומן'),
      AppNavItem(icon: AppIcons.folder, label: 'פרויקטים'),
      AppNavItem(icon: AppIcons.more, label: 'עוד'),
    ];

    testWidgets('its upper edge is the ink line, gathered and dripping over the chosen item', (tester) async {
      final index = ValueNotifier(0);
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.bottomCenter,
            child: ValueListenableBuilder<int>(
              valueListenable: index,
              builder: (_, i, _) => AppBottomNav(items: items, index: i, onChanged: (v) => index.value = v),
            ),
          ),
        ),
      );
      var line = _painters<InkLinePainter>(tester, AppBottomNav).single;
      expect(line.hangs, isTrue);
      expect(line.gather!.centre, closeTo(tester.getCenter(find.text('שיחות')).dx, 1));
      expect(line.gather!.drip, 1);

      index.value = 2;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      line = _painters<InkLinePainter>(tester, AppBottomNav).single;
      expect(line.gather!.centre, isNot(closeTo(tester.getCenter(find.text('שיחות')).dx, 1)), reason: 'the ink is on its way');
      await tester.pumpAndSettle();
      line = _painters<InkLinePainter>(tester, AppBottomNav).single;
      expect(line.gather!.centre, closeTo(tester.getCenter(find.text('פרויקטים')).dx, 1));
      expect(line.gather!.drip, 1);
    });

    testWidgets('the gathered ink and its drip end above the icons', (tester) async {
      await tester.pumpWidget(
        _app(Align(alignment: Alignment.bottomCenter, child: AppBottomNav(items: items, index: 0, onChanged: (_) {}))),
      );
      final top = tester.getTopLeft(find.byType(AppBottomNav)).dy;
      final icon = tester.getTopLeft(find.descendant(of: find.byType(AppBottomNav), matching: find.byType(AppGlyphIcon)).first).dy;
      // The ink at its thickest, plus the drip under it.
      expect(icon - top, greaterThanOrEqualTo(InkLine.weight + 1 + InkLine.gather + 8));
    });
  });

  group('the side navigation', () {
    const items = [SideNavItemData(icon: AppIcons.chat, label: 'שיחות'), SideNavItemData(icon: AppIcons.calendar, label: 'יומן')];

    Widget side(int index, {bool reduced = false}) => _app(
      Align(alignment: AlignmentDirectional.centerStart, child: SideNavigation(items: items, index: index, onChanged: (_) {})),
      size: const Size(1280, 800),
      reduced: reduced,
    );

    testWidgets('only the chosen row has the ink stroke, in the margin at its start edge', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(side(0));
      await tester.pumpAndSettle();
      final strokes = _painters<InkStrokePainter>(tester, SideNavigation).toList();
      expect(strokes.map((s) => s.shown), [1, 0]);
      final row = tester.getSize(find.byType(SideNavItem).first);
      expect(strokes.first.x, greaterThan(row.width), reason: 'right to left: the start edge is the right one');
      expect(strokes.first.x - row.width, lessThan(Space.lg), reason: 'inside the list\'s own margin');
    });

    testWidgets('choosing another row draws its stroke; with less motion it is simply there', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(side(0));
      await tester.pumpAndSettle();
      await tester.pumpWidget(side(1));
      await tester.pump(const Duration(milliseconds: 80));
      expect(_painters<InkStrokePainter>(tester, SideNavigation).last.shown, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_painters<InkStrokePainter>(tester, SideNavigation).map((s) => s.shown), [0, 1]);

      await tester.pumpWidget(side(0, reduced: true));
      await tester.pump();
      await tester.pump();
      expect(_painters<InkStrokePainter>(tester, SideNavigation).map((s) => s.shown), [1, 0]);
    });
  });
}
