import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/costs/data/cost_models.dart';
import 'package:companion/features/costs/logic/costs_format.dart';
import 'package:companion/features/costs/widgets/month_summary.dart';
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

    test('the month in one sentence: where it is heading against the budget', () {
      expect(monthStatus(seedMonth()), ('בקצב הזה החודש ייגמר בכ-586 ₪, 76 ₪ יותר מהתקציב.', CostTone.warn));
      expect(
        monthStatus(seedMonth((j) => (j['total'] as Map)['forecast'] = 450)),
        ('בקצב הזה החודש ייגמר בכ-450 ₪, בתוך התקציב.', CostTone.ok),
      );
      expect(
        monthStatus(seedMonth((j) => (j['total'] as Map)['amount'] = 530)),
        ('החודש כבר עבר את התקציב ב-20 ₪.', CostTone.over),
      );
      expect(monthStatus(seedMonth((j) => (j['total'] as Map)['budget'] = null)), ('בקצב הזה החודש ייגמר בכ-586 ₪.', CostTone.quiet));
      expect(monthStatus(seedMonth((j) => j['today'] = null)), ('החודש נגמר בתוך התקציב.', CostTone.ok));
    });

    test('a service row says one word on how it stands', () {
      final m = seedMonth();
      expect(serviceCaption(m.of(CostProvider.claude)), ('קרוב לתקציב', CostTone.warn));
      expect(serviceCaption(m.of(CostProvider.whatsapp)), ('עבר ב-4 ₪', CostTone.over));
      expect(serviceCaption(m.of(CostProvider.groq)), ('בתוכנית החינמית', CostTone.quiet));
      expect(isFree(m.of(CostProvider.groq)), isTrue);
      final off = seedMonth((j) => providerJson(j, 'claude')['status'] = 'not_configured');
      expect(serviceCaption(off.of(CostProvider.claude)), ('לא מחובר', CostTone.quiet));
    });

    test('a service says since when it is over its budget, or when it will be', () {
      final m = seedMonth();
      expect(serviceBudgetLine(m.of(CostProvider.whatsapp), running: true), ('עבר את התקציב ב-4 ₪, מאז 16 בדצמבר.', CostTone.over));
      expect(serviceBudgetLine(m.of(CostProvider.claude), running: true), ('בקצב הזה יעבור את התקציב בערך ב-29 בדצמבר.', CostTone.warn));
      expect(serviceBudgetLine(m.of(CostProvider.claude), running: false), ('נשארו 200 ₪ מהתקציב.', CostTone.ok));
      expect(serviceBudgetLine(m.of(CostProvider.groq), running: true), isNull);
    });

    test('bill lines are named for what they are to the studio, not the vendor', () {
      final wa = seedMonth().of(CostProvider.whatsapp);
      expect([for (final l in wa.lines) plainLineLabel(l)], ['תשובות ללקוחות', 'תזכורות ואישורי תור', 'הודעות שיווק']);
      expect(plainLineLabel(const CostLine(key: 'new_kind', label: 'משהו חדש')), 'משהו חדש');
      expect(serviceName(CostProvider.claude), 'הבוט');
    });

    test('free use is counted in what people count: messages, minutes', () {
      final wa = seedMonth().of(CostProvider.whatsapp).allowances.single;
      expect(allowanceValue(wa), '860 מתוך 1,000 הודעות');
      expect(freeUseLine(wa), '860 מתוך 1,000 החינמיות');
      final over = seedMonth((j) {
        final a = (providerJson(j, 'whatsapp')['allowances'] as List).single as Map<String, dynamic>;
        a['used'] = 1200;
        a['state'] = 'over';
      }).of(CostProvider.whatsapp).allowances.single;
      expect(freeUseLine(over), 'עברו את 1,000 החינמיות');
      final day = seedMonth().of(CostProvider.groq).allowances.firstWhere((a) => a.key == 'audio_day');
      expect(freeUseLine(day), '27 מתוך 120 דקות בחינם');
    });

    test('the page says which dollar rate converted it', () {
      final m = seedMonth();
      expect(footLine(m), 'המספרים מתעדכנים כל שעה. מה שמחויב בדולרים מוצג בשקלים, דולר = 3.363 ₪ (בנק ישראל).');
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
    testWidgets('the month, one sentence, then a plain row per service', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()));
      expect(find.text('עלויות חודשיות'), findsOneWidget);
      expect(find.text('בקצב הזה החודש ייגמר בכ-586 ₪, 76 ₪ יותר מהתקציב.'), findsOneWidget);
      for (final name in ['הבוט', 'הודעות וואטסאפ', 'תמלול הקלטות']) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      expect(find.text('עבר ב-4 ₪'), findsOneWidget);
      expect(find.text('חינם'), findsOneWidget);
      // No vendor tabs, no carousel, no daily chart.
      expect(find.byType(PageView), findsNothing);
      expect(find.byType(DailyBarsChart), findsNothing);
      expect(find.text('Claude'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a row opens its details in place, one at a time', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()));
      await tester.tap(find.text('הודעות וואטסאפ'));
      await settle(tester);
      expect(find.text('תשובות ללקוחות'), findsOneWidget);
      expect(find.text('860 מתוך 1,000 החינמיות'), findsOneWidget);
      expect(find.text('תזכורות ואישורי תור'), findsOneWidget);
      expect(find.text('הודעות שיווק'), findsNothing, reason: 'none were sent');
      expect(find.text('עבר את התקציב ב-4 ₪, מאז 16 בדצמבר.'), findsOneWidget);
      expect(find.text('מחויב על ידי Meta (WhatsApp)'), findsOneWidget);

      await tester.ensureVisible(find.text('תמלול הקלטות'));
      await tester.pump();
      await tester.tap(find.text('תמלול הקלטות'));
      await settle(tester);
      expect(find.text('תשובות ללקוחות'), findsNothing);
      expect(find.text('27 מתוך 120 דקות בחינם'), findsOneWidget);
      expect(find.textContaining('ל-Groq אין נתוני חיוב'), findsOneWidget);

      await tester.ensureVisible(find.text('הבוט'));
      await tester.pump();
      await tester.tap(find.text('הבוט'));
      await settle(tester);
      expect(find.text('טוקני פלט'), findsNothing, reason: 'vendor categories mean nothing to the studio');
      expect(find.text('צפי לסוף החודש'), findsOneWidget);
      expect(button('שינוי התקציב'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('on a desktop the column keeps its reading width', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()), size: const Size(1440, 1000));
      expect(tester.getSize(find.byType(MonthSummary)).width, lessThanOrEqualTo(640));
      expect(tester.takeException(), isNull);
    });

    testWidgets('in dark mode too', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()), theme: AppTheme.dark);
      await tester.tap(find.text('הודעות וואטסאפ'));
      await settle(tester);
      expect(find.byType(AppProgressBar), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without an Admin key the bot row says how to get one', (tester) async {
      final repo = FakeCostsRepository(seedMonth((j) => providerJson(j, 'claude')['status'] = 'not_configured'));
      await pumpCosts(tester, repo);
      expect(find.text('לא מחובר'), findsOneWidget);
      await tester.tap(find.text('הבוט'));
      await settle(tester);
      expect(find.textContaining('מפתח Admin'), findsWidgets);
      expect(button('איך יוצרים מפתח Admin'), findsOneWidget);
    });

    testWidgets('the budgets sheet saves and the page reloads', (tester) async {
      final repo = FakeCostsRepository(seedMonth());
      await pumpCosts(tester, repo);
      await tester.tap(find.bySemanticsLabel('תקציבים'));
      await settle(tester);
      await tester.enterText(
        find.descendant(of: find.widgetWithText(AppAmountField, 'תקציב חודשי לבוט'), matching: find.byType(EditableText)),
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
      expect(find.text('על מה משלמים'), findsOneWidget);
    });
  });
}
