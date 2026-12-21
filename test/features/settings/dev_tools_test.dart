import 'package:companion/features/settings/state/dev_tools_state.dart';
import 'package:companion/core/auth/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/ui/ui.dart' show AppRefresh;
import 'package:material_ui/material_ui.dart' show Scrollable;

import 'settings_support.dart';

Future<void> scrollToBottom(WidgetTester tester) async {
  // The list is long and builds its rows as they scroll in: a second drag reaches the end once the first has laid them out.
  for (var i = 0; i < 2; i++) {
    await tester.drag(
      find
          .descendant(
            of: find.byType(AppRefresh),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, -3000),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  group('dev tools', () {
    testWidgets(
      'are hidden when the server says it is not a development deployment',
      (tester) async {
        await pumpSettings(tester, FakeSettingsRepository());
        await scrollToBottom(tester);
        expect(find.text('כלי פיתוח'), findsNothing);
      },
    );

    testWidgets('are hidden from a staff member even in development', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        role: StaffRole.staff,
        devTools: FakeDevTools(isEnabled: true),
      );
      await scrollToBottom(tester);
      expect(find.text('כלי פיתוח'), findsNothing);
    });

    testWidgets(
      'reset only after the confirmation, and not when it is cancelled',
      (tester) async {
        final tools = FakeDevTools(isEnabled: true);
        await pumpSettings(tester, FakeSettingsRepository(), devTools: tools);
        await scrollToBottom(tester);
        expect(
          find.text('איפוס ${DevResetScope.payments.label}'),
          findsOneWidget,
        );

        await tester.tap(find.text('איפוס ${DevResetScope.payments.label}'));
        await settleSettings(tester);
        await tester.tap(find.text('ביטול'));
        await settleSettings(tester);
        expect(tools.resets, isEmpty);

        await scrollToBottom(tester);
        await tester.tap(find.text('איפוס ${DevResetScope.payments.label}'));
        await settleSettings(tester);
        await tester.tap(find.text('מחיקה'));
        await settleSettings(tester);
        expect(tools.resets, [DevResetScope.payments]);
      },
    );
  });
}
