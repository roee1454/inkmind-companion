import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

TimeGridEvent _e(int i) => TimeGridEvent(start: 600 + i * 30, end: 660 + i * 30, title: 'תור $i');

void main() {
  Future<void> pump(WidgetTester tester, List<TimeGridEvent> events, {VoidCallback? onDay}) async {
    await tester.binding.setSurfaceSize(const Size(1200, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: WeekBoard(
              days: [
                TimeGridColumn(title: 'ראשון', subtitle: '6.12', onHeaderTap: onDay),
                const TimeGridColumn(title: 'שבת', subtitle: '12.12', closedLabel: 'סגור', slim: true),
              ],
              rows: [
                WeekBoardRow(name: 'מאיה', initials: 'מל', cells: [WeekBoardCell(events: events), const WeekBoardCell()]),
                const WeekBoardRow(name: 'דן', initials: 'דכ', cells: [WeekBoardCell(offLabel: 'לא עובד'), WeekBoardCell()]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a row per person; a closed day is one column and a day off says so', (tester) async {
    await pump(tester, [_e(0)]);
    expect(find.text('מאיה'), findsOneWidget);
    expect(find.text('דן'), findsOneWidget);
    expect(find.text('10:00 עד 11:00'), findsOneWidget);
    expect(find.text('לא עובד'), findsOneWidget);
    expect(find.text('סגור'), findsOneWidget);
  });

  testWidgets('a full cell goes to one line each, then "עוד N", which opens the day', (tester) async {
    var day = 0;
    await pump(tester, [for (var i = 0; i < 4; i++) _e(i)], onDay: () => day++);
    expect(find.byType(TimeGridEventLine), findsNWidgets(4));
    await pump(tester, [for (var i = 0; i < 12; i++) _e(i)], onDay: () => day++);
    final shown = find.byType(TimeGridEventLine).evaluate().length;
    expect(shown, inExclusiveRange(1, 12));
    await tester.tap(find.text('עוד ${12 - shown}'));
    expect(day, 1);
    expect(tester.takeException(), isNull);
  });
}
