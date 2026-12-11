import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpToast(WidgetTester tester, {VoidCallback? onAction}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => AppToast.show(context, 'נשמר', actionLabel: 'ביטול', onAction: onAction),
                child: const Text('show'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pump();
  }

  testWidgets('the toast appears at the top edge, then leaves on its own', (tester) async {
    await pumpToast(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('נשמר'), findsOneWidget);
    expect(tester.getTopLeft(find.text('נשמר')).dy, lessThan(100));
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('נשמר'), findsNothing);
  });

  testWidgets('swiping the toast up dismisses it', (tester) async {
    await pumpToast(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.text('נשמר'), const Offset(0, -80));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('נשמר'), findsNothing);
  });

  testWidgets('the action runs and closes the toast', (tester) async {
    var undone = false;
    await pumpToast(tester, onAction: () => undone = true);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('ביטול'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(undone, isTrue);
    expect(find.text('נשמר'), findsNothing);
  });
}
