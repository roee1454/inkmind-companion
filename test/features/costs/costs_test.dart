import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/costs/data/cost_models.dart';
import 'package:companion/features/costs/logic/costs_format.dart';
import 'package:companion/features/costs/widgets/cost_card_parts.dart';
import 'package:companion/features/costs/widgets/provider_card.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'costs_support.dart';

void main() {
  group('words', () {
    test('money puts the symbol after the number, as every amount in the app', () {
      expect(money(1250), '1,250 ₪');
      expect(money(12, currency: 'USD'), '12 \$');
    });

    test('the trend compares with the previous month up to the same day', () {
      expect(trendLine(seedMonth()), '17% יותר מאשר עד 17 בנובמבר');
      expect(trendLine(seedMonth((j) => (j['total'] as Map)['previousToDate'] = 314)), 'כמו עד 17 בנובמבר');
      expect(trendLine(seedMonth((j) => j['today'] = null)), isNull);
    });

    test('a budget caption says since when it is over, or when it will be', () {
      final m = seedMonth();
      expect(budgetCaption(m.of(CostProvider.whatsapp)), '4 ₪ מעל התקציב, מאז 16 בדצמבר');
      expect(budgetCaption(m.of(CostProvider.claude)), 'בקצב הזה: חריגה ב-29 בדצמבר');
      expect(budgetCaptionEnd(m.of(CostProvider.claude), running: true), 'נשארו 200 ₪');
      expect(budgetCaptionEnd(m.of(CostProvider.whatsapp), running: true), 'תחזית 63 ₪');
      expect(budgetCaption(m.of(CostProvider.groq)), isNull);
    });

    test('allowances say what is left, and what happens past the limit', () {
      final wa = seedMonth().of(CostProvider.whatsapp).allowances.single;
      expect(allowanceValue(wa), '860 מתוך 1,000 הודעות');
      expect(allowanceCaption(wa), 'נשארו 140 בחינם');
      final over = seedMonth((j) {
        final a = (providerJson(j, 'whatsapp')['allowances'] as List).single as Map<String, dynamic>;
        a['used'] = 1200;
        a['state'] = 'over';
      }).of(CostProvider.whatsapp).allowances.single;
      expect(allowanceCaption(over), 'כל הודעת שירות נוספת מחויבת');
      final hour = seedMonth().of(CostProvider.groq).allowances.first;
      expect(allowanceReset(hour, seedNow), 'חלון מתגלגל של שעה');
    });

    test('the attention strip names the loudest trouble of each provider', () {
      final m = seedMonth();
      expect(attentionOf(m.of(CostProvider.claude)), 'Claude יחרוג ב-29.12');
      expect(attentionOf(m.of(CostProvider.whatsapp)), 'WhatsApp חרג');
      expect(attentionIsDanger(m.of(CostProvider.whatsapp)), isTrue);
      expect(attentionOf(m.of(CostProvider.groq)), isNull);
    });

    test('the page says which dollar rate converted it', () {
      final m = seedMonth();
      expect(rateLine(m.exchangeRate!, 'ILS', auto: true), 'דולר = 3.363 ₪ · בנק ישראל, 17.12');
      expect(rateLine(const ExchangeRate(value: 3.6, source: RateSource.manual), 'ILS', auto: false), 'דולר = 3.6 ₪ · שער ידני');
      expect(
        rateLine(const ExchangeRate(value: 3.6, source: RateSource.manual), 'ILS', auto: true),
        'דולר = 3.6 ₪ · השער השמור (השער היומי לא נמשך)',
      );
    });

    test('the last twelve months can be picked, newest first', () {
      final months = pickableMonths(DateTime(2026, 2, 10));
      expect(months, hasLength(12));
      expect(months.first, '2026-02');
      expect(months[2], '2025-12');
    });
  });

  group('page', () {
    testWidgets('on a phone: the summary first, then each service from its tab', (tester) async {
      final repo = FakeCostsRepository(seedMonth());
      await pumpCosts(tester, repo);
      expect(find.text('עלויות חודשיות'), findsOneWidget);
      expect(find.text('דבר אחד דורש תשומת לב'), findsNothing);
      expect(find.text('2 דורשים תשומת לב'), findsOneWidget);
      expect(find.textContaining('17% יותר'), findsOneWidget);

      await tester.tap(find.text('WhatsApp').first);
      await settle(tester);
      expect(find.text('הודעות שירות בחינם'), findsOneWidget);
      expect(find.text('860 מתוך 1,000 הודעות'), findsOneWidget);

      await tester.tap(find.text('Groq').first);
      await settle(tester);
      expect(find.textContaining('ל-Groq אין נתוני חיוב'), findsOneWidget);
      expect(find.text('בקשות היום'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('every card in the carousel is as tall as the tallest', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()));
      final pages = find.descendant(of: find.byType(PageView), matching: find.byType(CostCardFrame));
      final heights = {for (final e in pages.evaluate()) (e.renderObject! as RenderBox).size.height};
      expect(pages.evaluate().length, greaterThanOrEqualTo(2));
      expect(heights, hasLength(1));
      // The tallest is the Claude card, built off screen too.
      await tester.tap(find.text('Groq').first);
      await settle(tester);
      final after = {for (final e in pages.evaluate()) (e.renderObject! as RenderBox).size.height};
      expect(after, heights);
    });

    testWidgets('on a desktop every card is on the page at once', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()), size: const Size(1440, 1000));
      expect(find.byType(ProviderCard), findsNWidgets(3));
      expect(find.byType(DailyBarsChart), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('in dark mode too', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()), theme: AppTheme.dark);
      expect(find.byType(UsageMeter), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without an Admin key the Claude card says how to get one', (tester) async {
      final repo = FakeCostsRepository(seedMonth((j) => providerJson(j, 'claude')['status'] = 'not_configured'));
      await pumpCosts(tester, repo);
      await tester.tap(find.text('Claude').first);
      await settle(tester);
      expect(find.textContaining('מפתח Admin'), findsWidgets);
      expect(button('איך יוצרים מפתח Admin'), findsOneWidget);
    });

    testWidgets('the budgets sheet saves and the page reloads', (tester) async {
      final repo = FakeCostsRepository(seedMonth());
      await pumpCosts(tester, repo);
      await tester.tap(find.bySemanticsLabel('תקציבים ושער'));
      await settle(tester);
      await tester.enterText(
        find.descendant(of: find.widgetWithText(AppAmountField, 'תקציב חודשי ל-Claude'), matching: find.byType(EditableText)),
        '600',
      );
      await tester.tap(button('שמירה'));
      await settle(tester);
      expect(repo.calls, contains('save 600 30 3.6 true false'));
      expect(repo.calls.where((c) => c.startsWith('month')), hasLength(2));
    });

    testWidgets('a failed first load offers a retry', (tester) async {
      final repo = FakeCostsRepository(seedMonth())..failWith = AppError.network;
      await pumpCosts(tester, repo);
      expect(find.text('לא הצלחנו לטעון את העלויות'), findsOneWidget);
      repo.failWith = null;
      await tester.tap(button('ניסיון חוזר'));
      await settle(tester);
      expect(find.text('2 דורשים תשומת לב'), findsOneWidget);
    });
  });
}
