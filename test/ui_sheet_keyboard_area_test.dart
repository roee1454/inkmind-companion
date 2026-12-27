import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// An iPhone with its keyboard open leaves a sheet the upper half of the screen. The field being typed in must be seen
/// whole there, between the title and the button.
void main() {
  const keyboard = 370.0;

  Future<void> open(WidgetTester tester, {required Size screen, required Widget body}) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppSheet<void>(
                context,
                title: 'איך משלמים',
                body: body,
                footer: SheetActions(primaryLabel: 'שמירה', onPrimary: () {}),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester) async {
    await tester.showKeyboard(find.byType(TextField).first);
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
    await tester.pumpAndSettle();
  }

  Rect rect(WidgetTester tester, Finder f) => tester.getRect(f);

  void expectWhole(WidgetTester tester, Size screen, Finder field) {
    final title = rect(tester, find.text('איך משלמים'));
    final box = rect(tester, field);
    final save = rect(tester, find.byType(SheetActions));
    expect(title.top, greaterThan(0));
    expect(box.top, greaterThanOrEqualTo(title.bottom), reason: 'the top of the field is not under the title');
    expect(box.bottom, lessThanOrEqualTo(save.top), reason: 'the end of the field is not under the button');
    expect(save.bottom, lessThanOrEqualTo(screen.height - keyboard), reason: 'the button is above the keyboard');
  }

  testWidgets('a text area is seen whole above the keyboard', (tester) async {
    const screen = Size(402, 812);
    await open(tester, screen: screen, body: const AppTextArea(label: 'הוראות תשלום', maxLength: 1000));
    await type(tester);
    expectWhole(tester, screen, find.byType(AppTextArea));

    // It grows with what is typed, and the sheet with it.
    final before = rect(tester, find.text('איך משלמים')).top;
    await tester.enterText(find.byType(TextField), 'שורה\nשורה\nשורה\nשורה\nשורה');
    await tester.pumpAndSettle();
    expect(rect(tester, find.text('איך משלמים')).top, lessThan(before));
    expectWhole(tester, screen, find.byType(AppTextArea));
  });

  testWidgets('a sheet of one field stands on the keyboard with no empty room in it', (tester) async {
    const screen = Size(402, 812);
    await open(tester, screen: screen, body: const AppTextField(label: 'קישור'));
    await type(tester);
    expectWhole(tester, screen, find.byType(AppTextField));
    expect(rect(tester, find.byType(SheetActions)).bottom, greaterThan(screen.height - keyboard - 20));
  });

  testWidgets('a long form never passes the top of the screen, and goes back when the keyboard closes', (tester) async {
    const screen = Size(375, 667);
    await open(tester, screen: screen, body: const Column(children: [AppTextArea(label: 'הערה'), SizedBox(height: 900)]));
    final before = rect(tester, find.text('איך משלמים')).top;
    await type(tester);
    expect(rect(tester, find.text('איך משלמים')).top, inInclusiveRange(0, before));
    expect(rect(tester, find.byType(SheetActions)).bottom, lessThanOrEqualTo(screen.height - keyboard));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(rect(tester, find.text('איך משלמים')).top, closeTo(before, 1));
  });
}
