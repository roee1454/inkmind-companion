import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/widgets/appointment_table.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final now = DateTime(2026, 6, 10, 12);
  final lines = [
    AppointmentLine(id: 'a', what: 'סשן 2 מתוך 3', start: now.add(const Duration(days: 9)), status: ApptStatus.confirmed, waiting: false, price: 'טרם נקבע'),
    AppointmentLine(id: 'b', what: 'סשן 1 מתוך 3', start: now.subtract(const Duration(hours: 3)), status: ApptStatus.confirmed, waiting: true),
  ];

  Future<void> pump(WidgetTester tester, double width) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: AppointmentTable(
                lines: lines,
                columns: const [AppointmentColumn.what, AppointmentColumn.when, AppointmentColumn.status, AppointmentColumn.price],
                now: now,
                onClose: (_) {},
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('with room every fact has its column', (tester) async {
    await pump(tester, 700);
    expect(find.text('מועד'), findsOneWidget);
    expect(tester.getCenter(find.text('סשן 2 מתוך 3')).dy, tester.getCenter(find.text('טרם נקבע')).dy);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without room an appointment takes two lines and still says everything', (tester) async {
    await pump(tester, 310);
    expect(tester.takeException(), isNull);
    expect(find.text('מועד'), findsNothing, reason: 'the headings of the columns make room');
    final what = tester.getRect(find.text('סשן 2 מתוך 3'));
    expect(tester.getRect(find.widgetWithText(StatusBadge, 'אושר')).right, lessThan(what.left));
    expect(tester.getRect(find.text('טרם נקבע')).top, greaterThanOrEqualTo(what.bottom));
    expect(find.text('ממתין לסגירה'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'סגירת סשן'), findsOneWidget);
  });
}
