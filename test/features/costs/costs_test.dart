import 'dart:async';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/costs/data/cost_models.dart';
import 'package:companion/features/costs/logic/costs_format.dart';
import 'package:companion/features/costs/screens/costs_screen.dart';
import 'package:companion/features/costs/widgets/budget_bar.dart';
import 'package:companion/features/costs/widgets/month_pill.dart';
import 'package:companion/features/costs/widgets/service_line.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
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
      expect(serviceCaption(m.of(CostProvider.google)), ('קרוב לתקציב', CostTone.warn));
      expect(serviceCaption(m.of(CostProvider.whatsapp)), ('עבר ב-4 ₪', CostTone.over));
      expect(serviceCaption(m.of(CostProvider.groq)), ('בתוכנית החינמית', CostTone.quiet));
      expect(isFree(m.of(CostProvider.groq)), isTrue);
      final off = seedMonth((j) => providerJson(j, 'google')['status'] = 'not_configured');
      expect(serviceCaption(off.of(CostProvider.google)), ('לא מחובר', CostTone.quiet));
    });

    test('a service says since when it is over its budget, or when it will be', () {
      final m = seedMonth();
      expect(serviceBudgetLine(m.of(CostProvider.whatsapp), running: true), ('עבר את התקציב ב-4 ₪, מאז 16 בדצמבר.', CostTone.over));
      expect(serviceBudgetLine(m.of(CostProvider.google), running: true), ('בקצב הזה יעבור את התקציב בערך ב-29 בדצמבר.', CostTone.warn));
      expect(serviceBudgetLine(m.of(CostProvider.google), running: false), ('נשארו 200 ₪ מהתקציב.', CostTone.ok));
      expect(serviceBudgetLine(m.of(CostProvider.groq), running: true), isNull);
    });

    test('bill lines are named for what they are to the studio, not the vendor', () {
      final wa = seedMonth().of(CostProvider.whatsapp);
      expect([for (final l in wa.lines) plainLineLabel(l)], ['תשובות ללקוחות', 'תזכורות ואישורי תור', 'הודעות שיווק']);
      expect(plainLineLabel(const CostLine(key: 'new_kind', label: 'משהו חדש')), 'משהו חדש');
      expect(serviceName(CostProvider.google), 'הבוט');
    });

    test('a model of the bot that rounds to nothing is cheap, not free', () {
      final m = seedMonth((j) => ((providerJson(j, 'google')['lines'] as List)[1] as Map)['amount'] = 0);
      final bot = m.of(CostProvider.google);
      expect([for (final l in bot.lines) nothingText(bot, l)], [null, ('פחות מ-1 ₪', CostTone.quiet)]);
      final groq = m.of(CostProvider.groq);
      expect(nothingText(groq, const CostLine(key: 'voice_notes', label: '', amount: 0)), ('חינם', CostTone.ok));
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
      expect(find.text('Gemini 4 Hydrogen'), findsOneWidget);
      expect(find.textContaining('גוגל לא מאפשרת למשוך את החיוב'), findsOneWidget);
      expect(find.text('מחויב על ידי Google (Gemini) ו-Anthropic (Claude)'), findsOneWidget);
      expect(find.text('צפי לסוף החודש'), findsOneWidget);
      expect(button('שינוי התקציב'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('in dark mode too', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()), theme: AppTheme.dark);
      await tester.tap(find.text('הודעות וואטסאפ'));
      await settle(tester);
      expect(find.byType(AppProgressBar), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without a Gemini key the bot row says it is not active', (tester) async {
      final repo = FakeCostsRepository(seedMonth((j) => providerJson(j, 'google')['status'] = 'not_configured'));
      await pumpCosts(tester, repo);
      expect(find.text('לא מחובר'), findsOneWidget);
      await tester.tap(find.text('הבוט'));
      await settle(tester);
      expect(find.text(notConnectedText(CostProvider.google)), findsOneWidget);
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

  group('on a computer', () {
    const wide = Size(1440, 1200);
    const windows = [Size(1024, 700), Size(1100, 768), wide, Size(1920, 1080)];

    // One the picker offers, whenever the test runs: not the current month nor the seed's.
    String earlierMonth() => pickableMonths(DateTime.now()).skip(1).firstWhere((m) => m != seedMonth().month);
    MonthBar bar(WidgetTester tester) => tester.widget<MonthBar>(find.byType(MonthBar));
    Future<void> pick(WidgetTester tester, String month) async {
      await tester.tap(find.byType(MonthPill));
      await settle(tester);
      await tester.tap(find.widgetWithText(AppMenuItem, month));
      await settle(tester);
    }

    test('a line says only what the budget beside it does not', () {
      final m = seedMonth();
      (String, CostTone)? note(CostsMonth m, CostProvider p) => serviceNote(m.of(p), running: m.running);
      expect(note(m, CostProvider.google), ('יעבור בערך ב-29 בדצמבר', CostTone.warn));
      expect(note(m, CostProvider.whatsapp), ('עבר ב-4 ₪', CostTone.over));
      expect(note(m, CostProvider.groq), ('בתוכנית החינמית', CostTone.quiet));
      CostsMonth bot(Map<String, Object?> facts) => seedMonth((j) => providerJson(j, 'google').addAll(facts));
      expect(note(bot({'projectedOverOn': null, 'amount': 400}), CostProvider.google), ('קרוב לתקציב', CostTone.warn));
      expect(note(bot({'projectedOverOn': null, 'amount': 48}), CostProvider.google), isNull, reason: 'a tenth of the budget is not close to it');
      expect(note(bot({'status': 'failed'}), CostProvider.google), ('לא התעדכן', CostTone.over));
    });

    testWidgets('the month and its budget are one bar, and every service has a bar of its own', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpCosts(tester, FakeCostsRepository(seedMonth()), size: wide);
      expect(find.text('תקציב 510 ₪'), findsOneWidget);
      expect(find.bySemanticsLabel('314 ₪ מתוך תקציב של 510 ₪, צפי לסוף החודש 586 ₪'), findsOneWidget);
      for (final key in ['עד עכשיו', 'צפי לסוף החודש', 'מעל התקציב']) {
        expect(find.text(key), findsOneWidget, reason: key);
      }
      expect(find.descendant(of: find.byType(ServiceLine), matching: find.byType(BudgetBar)), findsNWidgets(2), reason: 'transcription has no budget');
      expect(find.text('מתוך 480 ₪'), findsOneWidget);
      expect(tester.getSize(find.byType(MonthBar)).width, 640);
      semantics.dispose();
    });

    testWidgets('a line opens in place, one at a time, and its budget can be changed from there', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()), size: wide);
      await tester.tap(find.text('הודעות וואטסאפ'));
      await settle(tester);
      expect(find.text('860 מתוך 1,000 החינמיות'), findsOneWidget);
      expect(find.text('הודעות שיווק'), findsNothing, reason: 'none were sent');
      expect(find.text('עבר את התקציב ב-4 ₪, מאז 16 בדצמבר.'), findsOneWidget);
      expect(find.text('עבר ב-4 ₪'), findsNothing, reason: 'the sentence under it says it');
      expect(find.text('מחויב על ידי Meta (WhatsApp).'), findsOneWidget);
      await tester.tap(find.text('הבוט'));
      await settle(tester);
      expect(find.text('860 מתוך 1,000 החינמיות'), findsNothing);
      await tester.tap(find.text('שינוי'));
      await settle(tester);
      expect(find.byType(AppAmountField), findsNWidgets(2));
    });

    for (final size in windows) {
      testWidgets('holds in a window ${size.width.round()} wide, also with very large sums', (tester) async {
        final big = seedMonth((j) {
          (j['total'] as Map<String, dynamic>).addAll({'amount': 1383284, 'budget': 2000000, 'forecast': 2583240});
          providerJson(j, 'google').addAll({'amount': 1284560, 'budget': 1000000, 'forecast': 2398876, 'overSince': '2026-12-13'});
          providerJson(j, 'whatsapp').addAll({
            'status': 'failed',
            'amount': 1098412,
            'budget': 1000000,
            'error': {'code': 'failed', 'message': 'לא הצלחנו למשוך נתונים מ-Meta. ננסה שוב בעוד רבע שעה.'},
          });
        });
        await pumpCosts(tester, FakeCostsRepository(big), size: size);
        for (final p in CostProvider.values) {
          final line = find.text(serviceName(p));
          await tester.ensureVisible(line);
          await tester.pump();
          await tester.tap(line);
          await settle(tester);
          expect(tester.takeException(), isNull, reason: '$p');
        }
      });
    }

    testWidgets('another month: the last figures stay until it is here, and the pill says what is on its way', (tester) async {
      final repo = FakeCostsRepository(seedMonth());
      await pumpCosts(tester, repo, size: wide);
      final before = earlierMonth();
      final hold = repo.hold = Completer<void>();
      repo.answer = seedMonth((j) => j.addAll({'month': before, 'today': null}));
      await tester.tap(find.byType(MonthPill));
      await settle(tester);
      await tester.tap(find.widgetWithText(AppMenuItem, monthLabel(before)));
      await settle(tester);
      expect(repo.calls.last, 'month $before');
      expect(bar(tester).month.running, isTrue, reason: 'still the month before');
      expect(tester.widget<AppMenuPill>(find.byType(AppMenuPill)).label, monthLabel(before));
      expect(tester.widget<AppMenuPill>(find.byType(AppMenuPill)).busy, isTrue);
      expect(tester.widget<AppButton>(button('תקציבים')).onPressed, isNull);
      hold.complete();
      await settle(tester);
      expect(bar(tester).month.running, isFalse);
      expect(tester.widget<AppMenuPill>(find.byType(AppMenuPill)).busy, isFalse);
    });

    testWidgets('a month that does not load goes back to the one before it and says why', (tester) async {
      final repo = FakeCostsRepository(seedMonth());
      await pumpCosts(tester, repo, size: wide);
      repo.failWith = AppError.network;
      await pick(tester, monthLabel(earlierMonth()));
      expect(find.text(AppError.network.message), findsOneWidget);
      expect(tester.widget<AppMenuPill>(find.byType(AppMenuPill)).label, 'דצמבר 2026');
      repo.failWith = null;
      await tester.tap(button('משיכת נתונים עכשיו'));
      await settle(tester);
      expect(repo.calls.last, 'refresh now', reason: 'what is fetched is the month on screen');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('fetching now shows on its button; when it fails the figures stay under a notice', (tester) async {
      final repo = FakeCostsRepository(seedMonth());
      await pumpCosts(tester, repo, size: wide);
      final hold = repo.hold = Completer<void>();
      await tester.tap(button('משיכת נתונים עכשיו'));
      await settle(tester);
      expect(tester.widget<AppButton>(button('מושכים…')).loading, isTrue);
      repo.failWith = AppError.network;
      hold.complete();
      await settle(tester);
      expect(find.text(offlineNotice), findsOneWidget);
      expect(find.byType(MonthBar), findsOneWidget);
    });

    testWidgets('without a budget there is no bar but a way to set one', (tester) async {
      await pumpCosts(
        tester,
        FakeCostsRepository(
          seedMonth((j) {
            (j['total'] as Map)['budget'] = null;
            providerJson(j, 'google').addAll({'budget': null, 'projectedOverOn': null});
          }),
        ),
        size: wide,
      );
      expect(find.byType(MonthBar), findsNothing);
      await tester.tap(button('הגדרת תקציב'));
      await settle(tester);
      expect(button('שמירה'), findsOneWidget);
    });

    testWidgets('a service that is not connected says what it takes', (tester) async {
      final repo = FakeCostsRepository(seedMonth((j) => providerJson(j, 'google').addAll({'status': 'not_configured', 'syncedAt': null})));
      await pumpCosts(tester, repo, size: wide);
      await tester.tap(find.text('הבוט'));
      await settle(tester);
      expect(find.text(notConnectedText(CostProvider.google)), findsOneWidget);
    });

    testWidgets('an artist who comes by address reads whose page it is, and nothing is asked of the server', (tester) async {
      final repo = FakeCostsRepository(seedMonth());
      await pumpCosts(tester, repo, size: wide, admin: false);
      expect(find.text('העמוד הזה לבעלים ולמנהלים'), findsOneWidget);
      expect(find.byType(MonthPill), findsNothing);
      expect(repo.calls, isEmpty);
    });

    testWidgets('the budgets: Enter saves, and what the server refuses is said under its field', (tester) async {
      final repo = FakeCostsRepository(seedMonth())
        ..saveFailsWith = const AppError(code: 'validation_failed', message: 'x', fields: {'usdRate': 'שער גבוה מדי'});
      await pumpCosts(tester, repo, size: wide);
      await tester.tap(button('תקציבים'));
      await settle(tester);
      await tester.enterText(find.descendant(of: find.widgetWithText(AppAmountField, 'תקציב חודשי לבוט'), matching: find.byType(EditableText)), '600');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      expect(repo.calls.last, 'save 600 30 3.6 true false');
      expect(find.text('שער גבוה מדי'), findsOneWidget);
      repo.saveFailsWith = null;
      await tester.tap(button('שמירה'));
      await settle(tester);
      expect(find.byType(AppAmountField), findsNothing);
      expect(find.byType(CostsScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('in dark mode too', (tester) async {
      await pumpCosts(tester, FakeCostsRepository(seedMonth()), size: wide, theme: AppTheme.dark);
      await tester.tap(find.text('תמלול הקלטות'));
      await settle(tester);
      expect(find.text('27 מתוך 120 דקות בחינם'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
