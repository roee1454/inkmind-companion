import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the keyboard does not push a short bottom sheet up', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppSheet<void>(context, title: 'כותרת', body: const Column(children: [AppTextField(label: 'שם'), SizedBox(height: 500)]), footer: const Text('פוטר')),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.text('כותרת')).dy;

    tester.view.viewInsets = const FakeViewPadding(bottom: 500); // 250 logical px of keyboard
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('כותרת')).dy, closeTo(before, 1));
    // the footer is still above the keyboard
    expect(tester.getBottomLeft(find.text('פוטר')).dy, lessThanOrEqualTo(800 - 250));
  });
}
