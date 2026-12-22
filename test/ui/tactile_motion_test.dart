import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Records the haptic ticks the platform channel is asked for.
List<String> _recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') calls.add(call.arguments as String);
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  return calls;
}

Widget _app(Widget child, {bool reduceMotion = false, InkLook look = InkLook.lively}) => MaterialApp(
  theme: AppTheme.light,
  builder: (_, app) => DisplayScope(look: DisplayLook(components: look), child: app!),
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Scaffold(body: child),
      ),
    ),
  ),
);

/// The horizontal scale of the transform a [TactileSpringWrapper] puts around [finder] (no drag, so no rotation).
double _scaleOf(WidgetTester tester, Finder finder) {
  final transform = tester.widget<Transform>(find.descendant(of: find.ancestor(of: finder, matching: find.byType(TactileSpringWrapper)), matching: find.byType(Transform)).first);
  return transform.transform.entry(0, 0);
}

void main() {
  group('rubber band', () {
    const config = TactileMotionConfig.balanced;

    test('never passes its limit, keeps the sign, and resists more the further it goes', () {
      expect(config.rubberBand(0, 10), 0);
      expect(config.rubberBand(10000, 10), lessThan(10));
      expect(config.rubberBand(-10000, 10), greaterThan(-10));
      final a = config.rubberBand(20, 10), b = config.rubberBand(40, 10);
      expect(b, greaterThan(a));
      expect(b - a, lessThan(a), reason: 'the second 20 px move it less than the first');
    });

    test('reduced motion keeps the springs but drops the follow, stretch and overshoot', () {
      final reduced = config.reduced();
      expect(reduced.pressMaxDrag, 0);
      expect(reduced.pressScale, 1);
      expect(reduced.navStretch, 0);
      expect(reduced.dampingRatio, greaterThanOrEqualTo(1));
      expect(reduced.stiffness, config.stiffness);
    });
  });

  group('press', () {
    testWidgets('a button squeezes while held and springs back when let go', (tester) async {
      await tester.pumpWidget(_app(Center(child: AppButton(label: 'שמירה', onPressed: () {}))));
      final gesture = await tester.startGesture(tester.getCenter(find.text('שמירה')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(_scaleOf(tester, find.text('שמירה')), lessThan(0.99));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_scaleOf(tester, find.text('שמירה')), closeTo(1, 0.001));
    });

    testWidgets('with reduced motion a button does not move', (tester) async {
      await tester.pumpWidget(_app(Center(child: AppButton(label: 'שמירה', onPressed: () {})), reduceMotion: true));
      final gesture = await tester.startGesture(tester.getCenter(find.text('שמירה')));
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump(const Duration(milliseconds: 200));
      expect(_scaleOf(tester, find.text('שמירה')), closeTo(1, 0.001));
      await gesture.up();
    });

    testWidgets('a release over the button is a tap even after the finger moved, with a light tick', (tester) async {
      final haptics = _recordHaptics(tester);
      var taps = 0;
      await tester.pumpWidget(_app(Center(child: SizedBox(width: 300, child: AppButton(label: 'שמירה', expand: true, onPressed: () => taps++)))));
      final gesture = await tester.startGesture(tester.getCenter(find.text('שמירה')));
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(haptics, contains('HapticFeedbackType.lightImpact'));
    });

    testWidgets('dragging well away from the button cancels the tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(Center(child: AppButton(label: 'שמירה', onPressed: () => taps++))));
      final gesture = await tester.startGesture(tester.getCenter(find.text('שמירה')));
      await gesture.moveBy(const Offset(0, 200));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(taps, 0);
    });

    testWidgets('a scroll that starts on a card scrolls and does not tap it', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          ListView(
            children: [
              for (var i = 0; i < 30; i++)
                Pressable(
                  onTap: () => taps++,
                  builder: (_, _) => SizedBox(height: 80, child: Center(child: Text('כרטיס $i'))),
                ),
            ],
          ),
        ),
      );
      await tester.drag(find.text('כרטיס 3'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(tester.getTopLeft(find.text('כרטיס 6')).dy, lessThan(300));
    });

    testWidgets('the wrapper leaves a child\'s own tap and long press alone', (tester) async {
      var taps = 0, longPresses = 0;
      await tester.pumpWidget(
        _app(
          Center(
            child: TactileSpringWrapper(
              child: GestureDetector(
                onTap: () => taps++,
                onLongPress: () => longPresses++,
                child: const SizedBox(width: 120, height: 60, child: Text('יעד')),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('יעד'));
      await tester.longPress(find.text('יעד'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(longPresses, 1);
    });
  });

  group('scrubbable navigation', () {
    // The island's indicator is the blot under the chosen item.
    double gatheredAt(WidgetTester tester) => tester
        .getCenter(find.descendant(of: find.byType(AppBottomNav), matching: find.byWidgetPredicate((w) => w is CustomPaint && w.painter is InkBlotPainter)))
        .dx;

    Widget nav(ValueNotifier<int> index) => Align(
      alignment: Alignment.bottomCenter,
      child: ValueListenableBuilder<int>(
        valueListenable: index,
        builder: (_, i, _) => AppBottomNav(
          items: const [
            AppNavItem(icon: AppIcons.chat, label: 'שיחות'),
            AppNavItem(icon: AppIcons.calendar, label: 'יומן'),
            AppNavItem(icon: AppIcons.folder, label: 'פרויקטים'),
            AppNavItem(icon: AppIcons.more, label: 'עוד'),
          ],
          index: i,
          onChanged: (v) => index.value = v,
        ),
      ),
    );

    testWidgets('a tap picks the item', (tester) async {
      final index = ValueNotifier(0);
      await tester.pumpWidget(_app(nav(index)));
      await tester.tap(find.text('פרויקטים'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(index.value, 2);
    });

    testWidgets('scrubbing across ticks once per item and picks the one it is let go over', (tester) async {
      final haptics = _recordHaptics(tester);
      final index = ValueNotifier(0);
      await tester.pumpWidget(_app(nav(index)));
      final from = tester.getCenter(find.text('שיחות'));
      final to = tester.getCenter(find.text('פרויקטים'));
      final gesture = await tester.startGesture(from);
      for (var i = 1; i <= 20; i++) {
        await gesture.moveTo(Offset.lerp(from, to, i / 20)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      // Stop over the item, then let go: no speed carries it further.
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(index.value, 2);
      expect(haptics.where((h) => h == 'HapticFeedbackType.selectionClick').length, 2, reason: 'יומן, then פרויקטים');
    });

    testWidgets('an item the parent does not select (More) sends the indicator home', (tester) async {
      var more = 0;
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.bottomCenter,
            child: AppBottomNav(
              items: const [AppNavItem(icon: AppIcons.chat, label: 'שיחות'), AppNavItem(icon: AppIcons.more, label: 'עוד')],
              index: 0,
              onChanged: (i) => more++,
            ),
          ),
          look: InkLook.regular,
        ),
      );
      final home = gatheredAt(tester);
      await tester.tap(find.text('עוד'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(more, 1);
      expect(gatheredAt(tester), closeTo(home, 1));
    });

    testWidgets('the indicator follows the finger 1:1 while held', (tester) async {
      final index = ValueNotifier(0);
      await tester.pumpWidget(_app(nav(index), look: InkLook.regular));
      final from = tester.getCenter(find.text('שיחות'));
      final to = tester.getCenter(find.text('יומן'));
      final gesture = await tester.startGesture(from);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(from, to, i / 10 * 0.6)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      // Still held, between the two items: the indicator sits under the finger, not on an item.
      await tester.pump(const Duration(milliseconds: 300));
      expect(gatheredAt(tester), closeTo(Offset.lerp(from, to, 0.6)!.dx, 1.5));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(index.value, 1);
      expect(gatheredAt(tester), closeTo(to.dx, 1));
    });

    testWidgets('where the ink moves the mark follows the finger just the same, and drips once it has arrived', (tester) async {
      final index = ValueNotifier(0);
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.topCenter,
            child: ValueListenableBuilder<int>(
              valueListenable: index,
              builder: (_, i, _) => AppTopBar(title: 'שיחות', tabs: const [AppTabData('הכל'), AppTabData('בוט'), AppTabData('צוות')], index: i, onChanged: (v) => index.value = v),
            ),
          ),
        ),
      );
      InkFlowPainter mark() => tester
          .widgetList<CustomPaint>(find.descendant(of: find.byType(AppTopBar), matching: find.byType(CustomPaint)))
          .map((p) => p.painter)
          .whereType<InkFlowPainter>()
          .single;
      final row = tester.getRect(find.descendant(of: find.byType(AppTopBar), matching: find.byType(ScrubbableNavWrapper)));
      double at() => row.left + mark().at;
      final from = tester.getCenter(find.text('הכל')), to = tester.getCenter(find.text('בוט'));
      expect(at(), closeTo(from.dx, 1));
      final gesture = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 400));
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(from, to, i / 10 * 0.6)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 300));
      expect(at(), closeTo(Offset.lerp(from, to, 0.6)!.dx, 1.5));
      await gesture.up();
      var dropped = 0;
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (mark().dropping > dropped) dropped = mark().dropping;
      }
      expect(at(), closeTo(to.dx, 1));
      expect(dropped, greaterThan(0));
      await tester.pumpAndSettle();
      expect(mark().dropping, 0, reason: 'at rest nothing moves');
    });

    testWidgets('the filters under a screen title can be tapped and scrubbed', (tester) async {
      final index = ValueNotifier(0);
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.topCenter,
            child: ValueListenableBuilder<int>(
              valueListenable: index,
              builder: (_, i, _) => AppTopBar(
                title: 'שיחות',
                tabs: const [AppTabData('הכל'), AppTabData('בוט'), AppTabData('צוות'), AppTabData('סגורות')],
                index: i,
                onChanged: (v) => index.value = v,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('צוות'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(index.value, 2);
      final from = tester.getCenter(find.text('צוות'));
      final to = tester.getCenter(find.text('סגורות'));
      final gesture = await tester.startGesture(from);
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(Offset.lerp(from, to, i / 10)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(index.value, 3);
    });

    testWidgets('a touch whose end never arrived does not leave the bar stuck', (tester) async {
      final index = ValueNotifier(0);
      await tester.pumpWidget(_app(nav(index)));
      // The browser hands this touch to a native gesture and never reports its end.
      final lost = await tester.startGesture(tester.getCenter(find.text('יומן')), pointer: 1);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('פרויקטים'), pointer: 2, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(index.value, 2);
      await lost.cancel();
      await tester.pumpAndSettle();
      expect(index.value, 2);
    });

    testWidgets('the segmented control picks what it is tapped on', (tester) async {
      var picked = 0;
      await tester.pumpWidget(_app(Center(child: AppSegmentedControl(options: const ['רשימה', 'שבוע', 'חודש'], selectedIndex: 0, onChanged: (i) => picked = i))));
      await tester.tap(find.text('חודש'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(picked, 2);
    });
  });

  group('sheet', () {
    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showAppSheet<void>(context, title: 'כותרת', body: const SizedBox(height: 300, child: Text('תוכן'))),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('a short drag down springs back open', (tester) async {
      await open(tester);
      final top = tester.getTopLeft(find.text('כותרת')).dy;
      await tester.drag(find.text('כותרת'), const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(find.text('כותרת'), findsOneWidget);
      expect(tester.getTopLeft(find.text('כותרת')).dy, closeTo(top, 1));
    });

    testWidgets('a fling down closes it', (tester) async {
      await open(tester);
      await tester.fling(find.text('כותרת'), const Offset(0, 120), 1500);
      await tester.pumpAndSettle();
      expect(find.text('כותרת'), findsNothing);
    });

    testWidgets('pulling up past open gives only a little, then springs back', (tester) async {
      await open(tester);
      final top = tester.getTopLeft(find.text('כותרת')).dy;
      final gesture = await tester.startGesture(tester.getCenter(find.text('כותרת')));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, -40));
        await tester.pump(const Duration(milliseconds: 16));
      }
      final pulled = top - tester.getTopLeft(find.text('כותרת')).dy;
      expect(pulled, greaterThan(10));
      expect(pulled, lessThan(TactileMotionConfig.balanced.sheetOverdrag));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('כותרת')).dy, closeTo(top, 1));
    });

    testWidgets('a tap on the scrim closes it', (tester) async {
      await open(tester);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text('כותרת'), findsNothing);
    });
  });

  group('toast', () {
    Future<void> show(WidgetTester tester) async {
      await tester.pumpWidget(
        _app(Builder(builder: (context) => Center(child: TextButton(onPressed: () => AppToast.show(context, 'נשמר'), child: const Text('show'))))),
      );
      await tester.tap(find.text('show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('a sideways swipe throws it out', (tester) async {
      await show(tester);
      await tester.fling(find.text('נשמר'), const Offset(-200, 0), 1200);
      await tester.pumpAndSettle();
      expect(find.text('נשמר'), findsNothing);
    });

    testWidgets('a short drag springs back and the toast stays', (tester) async {
      await show(tester);
      final top = tester.getTopLeft(find.text('נשמר'));
      final gesture = await tester.startGesture(tester.getCenter(find.text('נשמר')));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getTopLeft(find.text('נשמר')).dy - top.dy, lessThan(TactileMotionConfig.balanced.toastRubber), reason: 'down resists');
      await gesture.up();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.getTopLeft(find.text('נשמר')).dy, closeTo(top.dy, 1));
      // Clear the toast's timer before the test ends.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });
}
