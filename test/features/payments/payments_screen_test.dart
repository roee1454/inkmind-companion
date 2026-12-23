import 'dart:async';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/payments/data/payment_models.dart';
import 'package:companion/features/payments/state/payments_state.dart';
import 'package:companion/features/payments/widgets/payment_widgets.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'payments_support.dart';

/// The two totals are the switch between the lists.
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(AppTopBar), matching: find.text(label == 'מקדמות' ? 'מקדמות' : 'חובות')));
  await settlePayments(tester);
}

void main() {
  group('the page', () {
    testWidgets('shows the two totals with their counts and the largest debt first', (tester) async {
      await pumpPayments(tester, mockPaymentsRepository());
      expect(find.text('חובות'), findsOneWidget);
      expect(find.text('מקדמות'), findsOneWidget);
      expect(find.text('חוב פתוח'), findsOneWidget);
      expect(find.text('3 פרויקטים'), findsOneWidget);
      expect(find.text('₪3,900'), findsNothing, reason: 'the total is a big number with a small symbol, not one string');
      expect(find.text('3,900'), findsOneWidget);
      final debts = find.byType(DebtTile);
      expect(debts, findsNWidgets(3));
      expect(find.descendant(of: debts.first, matching: find.text('₪2,500')), findsOneWidget, reason: 'largest first');
    });

    testWidgets('the other tab lists the deposits that were not received, with the amount asked for', (tester) async {
      await pumpPayments(tester, mockPaymentsRepository());
      await tapTab(tester, 'מקדמות');
      expect(find.byType(DepositTile), findsNWidgets(2));
      expect(find.byType(DebtTile), findsNothing);
    });

    testWidgets('tapping a summary tile opens its list', (tester) async {
      await pumpPayments(tester, mockPaymentsRepository());
      await tester.tap(find.descendant(of: find.byType(AppTopBar), matching: find.text('מקדמות')));
      await settlePayments(tester);
      expect(find.byType(DepositTile), findsWidgets);
      await tester.tap(find.descendant(of: find.byType(AppTopBar), matching: find.text('חובות')));
      await settlePayments(tester);
      expect(find.byType(DebtTile), findsWidgets);
    });

    testWidgets('searching narrows the list, and a search without hits offers to clear it', (tester) async {
      await pumpPayments(tester, mockPaymentsRepository());
      await openTopBarSearch(tester);
      await tester.enterText(find.byType(TextField).first, 'zzzz');
      await settlePayments(tester);
      expect(find.byType(DebtTile), findsNothing);
      expect(find.text('לא נמצאו תוצאות'), findsOneWidget);
      await tester.tap(find.text('ניקוי הסינון'));
      await settlePayments(tester);
      expect(find.byType(DebtTile), findsNWidgets(3));
    });

    testWidgets('a minimum amount hides the small debts and deposits', (tester) async {
      final p = await pumpPayments(tester, mockPaymentsRepository());
      p.container.read(paymentsMinAmountProvider.notifier).set(1000);
      await settlePayments(tester);
      expect(find.byType(DebtTile), findsNWidgets(2));
      p.container.read(paymentsMinAmountProvider.notifier).set(null);
      await settlePayments(tester);
      expect(find.byType(DebtTile), findsNWidgets(3));
    });

    testWidgets('the amount filter sheet takes a currency field and applies it', (tester) async {
      final p = await pumpPayments(tester, mockPaymentsRepository());
      await tester.tap(find.bySemanticsLabel('סינון לפי סכום'));
      await settlePayments(tester);
      expect(find.text('סכום מינימלי'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '2000');
      await tester.tap(find.text('הצגת התוצאות'));
      await settlePayments(tester);
      expect(p.container.read(paymentsMinAmountProvider), 2000);
      expect(find.byType(DebtTile), findsOneWidget);
    });
  });

  group('a debt', () {
    testWidgets('opens the project\'s ledger with the balance, and links to the project, the chat and the customer', (tester) async {
      final p = await pumpPayments(tester, mockPaymentsRepository());
      await tester.tap(find.byType(DebtTile).at(1));
      await settlePayments(tester);
      expect(find.text('כספי הפרויקט'), findsOneWidget);
      expect(find.text('יתרה לתשלום'), findsOneWidget);
      expect(find.text('₪1,100'), findsWidgets);
      expect(find.byType(LedgerRow), findsNWidgets(3));
      expect(find.text('ממתין לאימות'), findsOneWidget);
      expect(find.textContaining('מחכה לאימות'), findsOneWidget, reason: 'the banner about the receipt that is not counted yet');
      await tester.tap(find.text('פתיחת הפרויקט'));
      await settlePayments(tester);
      expect(p.location, '/projects/p-1');
    });
  });

  group('a missing deposit', () {
    testWidgets('is marked as received with the amount that came, and leaves the list', (tester) async {
      await pumpPayments(tester, mockPaymentsRepository());
      await tapTab(tester, 'מקדמות');
      await tester.tap(find.byType(DepositTile).first);
      await settlePayments(tester);
      expect(find.text('קבלת מקדמה'), findsOneWidget);
      expect(find.text('סכום שהתקבל'), findsOneWidget);
      await tester.tap(find.text('סימון המקדמה כשולמה'));
      await settlePayments(tester);
      expect(find.byType(DepositTile), findsOneWidget);
      expect(find.textContaining('סומנה כשולמה'), findsOneWidget);
    });

    testWidgets('cannot be marked with an empty amount', (tester) async {
      await pumpPayments(tester, mockPaymentsRepository());
      await tapTab(tester, 'מקדמות');
      await tester.tap(find.byType(DepositTile).first);
      await settlePayments(tester);
      final field = find.descendant(of: find.byType(AppTextField), matching: find.byType(TextField));
      await tester.enterText(field.last, '');
      await tester.tap(find.text('סימון המקדמה כשולמה'));
      await settlePayments(tester);
      expect(find.text('נא להזין סכום מקדמה גדול מאפס'), findsOneWidget);
      expect(find.byType(DepositTile), findsNWidgets(2), reason: 'nothing was sent');
    });

    testWidgets('keeps the sheet open and says why when the server refuses', (tester) async {
      final repo = FlakyPaymentsRepository(mockPaymentsRepository())..actionFailure = AppError.network;
      await pumpPayments(tester, repo);
      await tapTab(tester, 'מקדמות');
      await tester.tap(find.byType(DepositTile).first);
      await settlePayments(tester);
      await tester.tap(find.text('סימון המקדמה כשולמה'));
      await settlePayments(tester);
      expect(find.text('קבלת מקדמה'), findsOneWidget);
      expect(find.byType(AppBanner), findsOneWidget);
    });
  });

  group('the states', () {
    testWidgets('loading shows skeletons, not an empty page', (tester) async {
      final repo = FlakyPaymentsRepository(mockPaymentsRepository())..hold = Completer<void>();
      await pumpPayments(tester, repo, settle: false);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(PaymentsSkeleton), findsOneWidget);
      expect(find.byType(DebtTile), findsNothing);
      expect(find.text('אין חובות פתוחים'), findsNothing);
      repo.hold!.complete();
      await settlePayments(tester);
      expect(find.byType(DebtTile), findsNWidgets(3));
    });

    testWidgets('empty shows what each tab is for', (tester) async {
      final repo = FlakyPaymentsRepository(mockPaymentsRepository())..answer = PaymentsOverview.empty;
      await pumpPayments(tester, repo);
      expect(find.text('אין חובות פתוחים'), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(AppTopBar), matching: find.text('מקדמות')));
      await settlePayments(tester);
      expect(find.text('כל המקדמות שולמו'), findsOneWidget);
    });

    testWidgets('a failed first load offers a retry that works', (tester) async {
      final repo = FlakyPaymentsRepository(mockPaymentsRepository())..failure = AppError.network;
      await pumpPayments(tester, repo);
      expect(find.text('לא הצלחנו לטעון את התשלומים'), findsOneWidget);
      expect(find.text('אין חיבור לשרת. בדקו את החיבור ונסו שוב.'), findsOneWidget);
      repo.failure = null;
      await tester.tap(find.text('ניסיון חוזר'));
      await settlePayments(tester);
      expect(find.byType(DebtTile), findsNWidgets(3));
    });

    testWidgets('offline keeps the last list and says so', (tester) async {
      final repo = FlakyPaymentsRepository(mockPaymentsRepository());
      final p = await pumpPayments(tester, repo);
      repo.failure = AppError.network;
      await p.container.read(paymentsProvider.notifier).refresh();
      await settlePayments(tester);
      expect(find.byType(PaymentsOfflineBanner), findsOneWidget);
      expect(find.byType(DebtTile), findsNWidgets(3));
    });
  });

  testWidgets('on a computer a long list of debts is in pages that fit the window, and the other tab starts from its first page', (tester) async {
    await pumpPayments(tester, mockPaymentsRepository(preset: 'unpaid_deposits'), size: const Size(1280, 640));
    expectPageFits(tester);
    final first = find.byType(DebtTile).hitTestable().evaluate().length;
    expect(first, inExclusiveRange(0, 8), reason: 'eight projects owe money, and they do not fit');
    await nextPage(tester);
    await settlePayments(tester);
    expectPageFits(tester);
    expect(pagerOf(tester).page, 1);

    await tapTopTab(tester, 'מקדמות');
    await settlePayments(tester);
    expect(find.byType(DepositTile).hitTestable(), findsWidgets);
    expect(pagerOf(tester).page, 0);
    expectPageFits(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a phone keeps one scrolling list of debts', (tester) async {
    await pumpPayments(tester, mockPaymentsRepository(preset: 'unpaid_deposits'));
    expect(find.byType(PagedList), findsNothing);
    expect(find.byType(AppPager), findsNothing);
  });

  testWidgets('on a wide screen a debt opens beside the list', (tester) async {
    await pumpPayments(tester, mockPaymentsRepository(), size: const Size(1280, 900));
    expect(find.text('בחרו חוב כדי לראות את הכספים של הפרויקט'), findsNothing, reason: 'the largest debt opens by itself');
    await tester.tap(find.byType(DebtTile).last);
    await settlePayments(tester);
    expect(find.text('יתרה לתשלום'), findsOneWidget);
    expect(find.byType(DebtTile), findsNWidgets(3), reason: 'the list stays');
  });
}
