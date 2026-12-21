import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _weekdays = ['ראשון', 'שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת'];

Future<void> _pump(WidgetTester tester, List<MonthGridDay> days, {Size size = const Size(1400, 900)}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: MonthGrid(weekdays: _weekdays, days: days)),
      ),
    ),
  );
}

List<MonthGridDay> _month({List<TimeGridEvent> onFirst = const [], VoidCallback? onFirstTap}) => [
  for (var i = 0; i < 35; i++)
    MonthGridDay(
      date: DateTime(2026, 11, 29 + i),
      inMonth: i >= 2 && i < 33,
      closedLabel: i % 7 == 6 ? 'סגור' : null,
      events: i == 2 ? onFirst : const [],
      onTap: i == 2 ? onFirstTap : null,
    ),
];

void main() {
  testWidgets('shows the weekdays, a row per week and the first of the month by its month', (tester) async {
    await _pump(tester, _month());
    for (final d in _weekdays) {
      expect(find.text(d), findsOneWidget);
    }
    expect(find.text('1.12'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    expect(find.text('סגור'), findsNWidgets(5));
  });

  testWidgets('an event shows its start and title, and a click opens it', (tester) async {
    var opened = 0;
    await _pump(tester, _month(onFirst: [TimeGridEvent(start: 600, end: 660, title: 'דנה לוי', onTap: () => opened++)]));
    expect(find.text('דנה לוי'), findsOneWidget);
    expect(find.textContaining('10:00'), findsOneWidget);
    await tester.tap(find.text('דנה לוי'));
    expect(opened, 1);
  });

  testWidgets('a day with more than fit shows what it can and "עוד N", which opens the day', (tester) async {
    var day = 0;
    await _pump(
      tester,
      _month(onFirst: [for (var i = 0; i < 9; i++) TimeGridEvent(start: 600 + i * 30, end: 630 + i * 30, title: 'תור $i')], onFirstTap: () => day++),
      size: const Size(1400, 700),
    );
    final more = find.textContaining('עוד ');
    expect(more, findsOneWidget);
    final shown = find.textContaining('תור ').evaluate().length;
    expect(shown, lessThan(9));
    expect(find.text('עוד ${9 - shown}'), findsOneWidget);
    await tester.tap(more);
    expect(day, 1);
  });
}
