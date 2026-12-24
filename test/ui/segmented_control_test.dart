import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A segmented control whose options are not all as wide, and one with nothing chosen.
void main() {
  Future<ValueNotifier<int>> pump(WidgetTester tester, {List<int>? flex, int index = 0}) async {
    final chosen = ValueNotifier(index);
    addTearDown(chosen.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: SizedBox(
              width: 308,
              child: ValueListenableBuilder(
                valueListenable: chosen,
                builder: (_, i, _) => AppSegmentedControl(options: const ['אחד ארוך', 'ב', 'ג'], flex: flex, selectedIndex: i, onChanged: (i) => chosen.value = i),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return chosen;
  }

  /// Where the marker is, from the start of the control (the right in Hebrew), and how wide.
  ({int start, int width}) marker(WidgetTester tester) {
    final box = tester.getRect(find.byWidgetPredicate((w) => w is DecoratedBox && w.child == null && (w.decoration as BoxDecoration).color == AppColors.light.actionPrimary));
    return (start: (tester.getRect(find.byType(AppSegmentedControl)).right - box.right).round(), width: box.width.round());
  }

  double shown(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(find.descendant(of: find.byType(AppSegmentedControl), matching: find.byType(AnimatedOpacity)))
      .opacity;

  testWidgets('the marker is as wide as the option it is on', (tester) async {
    final chosen = await pump(tester, flex: const [2, 1, 1]);
    expect(marker(tester), (start: 5, width: 149));
    await tester.tap(find.text('ג'));
    await tester.pumpAndSettle();
    expect(chosen.value, 2);
    expect(marker(tester), (start: 228, width: 75));
  });

  testWidgets('a tap chooses the option under the finger, right up to its edge', (tester) async {
    final chosen = await pump(tester, flex: const [2, 1, 1], index: 2);
    final right = tester.getRect(find.byType(AppSegmentedControl)).right, y = tester.getCenter(find.byType(AppSegmentedControl)).dy;
    for (final (from, option) in const [(10.0, 0), (150.0, 0), (158.0, 1), (225.0, 1), (233.0, 2)]) {
      await tester.tapAt(Offset(right - from, y));
      await tester.pumpAndSettle();
      expect(chosen.value, option, reason: '$from');
    }
  });

  testWidgets('with nothing chosen there is no marker until something is', (tester) async {
    final chosen = await pump(tester, index: -1);
    expect(shown(tester), 0);
    await tester.tap(find.text('ב'));
    await tester.pumpAndSettle();
    expect((chosen.value, shown(tester)), (1, 1.0));
    expect(marker(tester), (start: 104, width: 99));
    chosen.value = -1;
    await tester.pumpAndSettle();
    expect(shown(tester), 0);
    expect(tester.takeException(), isNull);
  });
}
