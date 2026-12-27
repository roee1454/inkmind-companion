import 'dart:async';

import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/projects/data/project_models.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/features/projects/modals/project_modals.dart' show showCloseSession;
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../projects/projects_support.dart';

/// Closing a session takes off what the customer already paid: project p-10 has a deposit of 200 from its consultation, and
/// pa-24 is its first session.
void main() {
  Future<ProjectsRepository> open(WidgetTester tester, {Size size = const Size(390, 1400), List<Override> overrides = const []}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await warmUp(tester);
    final client = mockApiClient();
    final container = ProviderContainer(overrides: [apiClientProvider.overrideWithValue(client), ...overrides]);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => DeskScope(desk: size.width < 700 ? Desk.none : Desk.card, child: child!),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Builder(
                builder: (context) => AppButton(label: 'פתיחה', onPressed: () => showCloseSession(context, 'pa-24')),
              ),
            ),
          ),
        ),
      ),
    );
    await settleProjects(tester);
    await tester.tap(find.text('פתיחה'));
    await settleProjects(tester);
    return ProjectsRepository(client.api);
  }

  Finder amount(int value, AmountStyle style) => find.byWidgetPredicate((w) => w is AmountDisplay && w.value == value && w.style == style);
  AppButton close(WidgetTester tester) => tester.widget<AppButton>(find.widgetWithText(AppButton, 'סגירת הסשן'));

  for (final (name, size) in [('a phone', const Size(390, 1400)), ('a computer', const Size(1440, 1200))]) {
    testWidgets("the consultation's deposit comes off the full price, and only the rest is recorded, on $name", (tester) async {
      final repo = await open(tester, size: size);
      await tester.enterText(find.descendant(of: find.byType(AppAmountField), matching: find.byType(EditableText)), '1200');
      await settleProjects(tester);
      expect(amount(1200, AmountStyle.normal), findsOneWidget);
      expect(amount(200, AmountStyle.deducted), findsOneWidget);
      expect(amount(1000, AmountStyle.normal), findsOneWidget);
      expect(find.text('איך שילמו עכשיו ₪1,000'), findsOneWidget);

      await tester.tap(find.text('מזומן'), warnIfMissed: false);
      await settleProjects(tester);
      await tester.tap(find.widgetWithText(AppButton, 'סגירת הסשן'));
      await settleProjects(tester);
      ProjectFinance? ledger;
      unawaited(repo.finance('p-10').then((f) => ledger = f));
      await settleProjects(tester);
      final after = ledger!;
      expect((after.billed, after.paid, after.due, after.credit), (1200, 1200, 0, 0));
      expect(after.payments.singleWhere((p) => p.kind == 'payment').amount, 1000);
    });
  }

  testWidgets('without the ledger the session cannot be closed at the full price by mistake', (tester) async {
    await open(tester, overrides: [projectFinanceProvider.overrideWith((ref, id) => Future<ProjectFinance>.error(AppError.unexpected))]);
    expect(find.text('לא הצלחנו לבדוק מה כבר שולם.'), findsOneWidget);
    expect(close(tester).onPressed, isNull);
  });
}
