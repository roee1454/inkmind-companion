import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

TimeGridEvent _e(int start, int end, [String title = '']) => TimeGridEvent(start: start, end: end, title: title);

void main() {
  group('lanes', () {
    test('events that do not overlap each take the whole width', () {
      final out = layoutLanes([_e(600, 660), _e(660, 720)]);
      expect(out.map((p) => (p.lane, p.lanes)), [(0, 1), (0, 1)]);
    });

    test('overlapping events share the width, and a lane is reused once it is free', () {
      // 10-12 overlaps 11-12:30; 12-13 starts when the first lane is free again, but still overlaps the second.
      final out = layoutLanes([_e(600, 720, 'a'), _e(660, 750, 'b'), _e(720, 780, 'c')]);
      final byTitle = {for (final p in out) p.e.title: p};
      expect(byTitle['a']!.lane, 0);
      expect(byTitle['b']!.lane, 1);
      expect(byTitle['c']!.lane, 0);
      expect(out.map((p) => p.lanes).toSet(), {2});
    });

    test('a later group starts again with one lane', () {
      final out = layoutLanes([_e(600, 700), _e(610, 700), _e(800, 860)]);
      expect(out.last.lanes, 1);
    });
  });

  testWidgets('shows a header per column, places events and calls their taps', (tester) async {
    var tapped = 0, header = 0, empty = 0;
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: TimeGrid(
              startHour: 10,
              endHour: 18,
              columns: [
                TimeGridColumn(
                  title: 'ראשון',
                  subtitle: '21.12',
                  onHeaderTap: () => header++,
                  onEmptyTap: () => empty++,
                  events: [TimeGridEvent(start: 600, end: 720, title: 'דנה לוי', onTap: () => tapped++)],
                ),
                const TimeGridColumn(title: 'שבת', subtitle: '27.12', closedLabel: 'סגור'),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('ראשון'), findsOneWidget);
    expect(find.text('סגור'), findsOneWidget);
    expect(find.text('12:00'), findsOneWidget, reason: 'the hour gutter');

    final block = tester.getRect(find.text('דנה לוי'));
    final ten = tester.getRect(find.text('11:00')).center.dy - (tester.getRect(find.text('12:00')).center.dy - tester.getRect(find.text('11:00')).center.dy);
    expect(block.top, closeTo(ten, 12), reason: 'a 10:00 event starts at the 10:00 line');

    await tester.tap(find.text('דנה לוי'));
    await tester.tap(find.text('ראשון'));
    await tester.tapAt(Offset(block.center.dx, tester.getRect(find.text('16:00')).center.dy));
    expect((tapped, header, empty), (1, 1, 1));
  });
}
