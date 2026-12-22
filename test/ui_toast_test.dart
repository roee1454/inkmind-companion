import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Long enough, frame by frame, for a toast to gather into its drop and fall out of sight.
Future<void> leave(WidgetTester tester) async {
  for (var i = 0; i < 90; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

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
    await leave(tester);
    expect(find.text('נשמר'), findsNothing);
  });

  testWidgets('swiping the toast up dismisses it', (tester) async {
    await pumpToast(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.text('נשמר'), const Offset(0, -80));
    await leave(tester);
    expect(find.text('נשמר'), findsNothing);
  });

  testWidgets('the action runs and closes the toast', (tester) async {
    var undone = false;
    await pumpToast(tester, onAction: () => undone = true);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('ביטול'));
    await leave(tester);
    expect(undone, isTrue);
    expect(find.text('נשמר'), findsNothing);
  });
}
