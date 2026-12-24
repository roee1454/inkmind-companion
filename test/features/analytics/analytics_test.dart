import 'dart:async';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/analytics/data/analytics_models.dart';
import 'package:companion/features/analytics/logic/analytics_text.dart';
import 'package:companion/features/analytics/state/analytics_state.dart';
import 'package:companion/features/analytics/widgets/answer_row.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/finders.dart';
import 'analytics_support.dart';

/// Scrolls to a row or a button and taps it: an open answer pushes the ones under it off the screen.
Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

(String, String?, String?) _line(Question q, InquiriesReport r) {
  final a = answerFor(q, r);
  return (a.text, a.figure, a.caption);
}

void main() {
  group('words', () {
    test('the sentence under the number says what came of the inquiries', () {
      expect(heroSentence(seedReport('30d')), '27 מהן קיבלו הצעת מחיר, ו-17 קבעו תור.');
      expect(heroSentence(seedReport('few')), 'אחת מהן קיבלה הצעת מחיר. עוד אין תורים.');
      expect(heroSentence(seedReport('empty')), 'אף לקוח חדש לא כתב לסטודיו בתקופה הזו.');
      expect(heroSentence(seedReport('30d', (j) => (j['journey'] as Map)['booked'] = 1)), '27 מהן קיבלו הצעת מחיר, ואחת קבעה תור.');
      expect(
        heroSentence(seedReport('few', (j) => (j['journey'] as Map)['quoted'] = 0)),
        'אף אחת מהן עוד לא קיבלה הצעת מחיר או קבעה תור.',
      );
      expect(
        heroSentence(seedReport('few', (j) {
          j['inquiries'] = 1;
          (j['journey'] as Map)['booked'] = 1;
        })),
        'היא הפכה לתור.',
      );
    });

    test('each question is answered in a line, with the figure behind it', () {
      final r = seedReport('30d');
      expect(_line(Question.sources, r), ('הכי הרבה מאינסטגרם', '19', 'מתוך 46'));
      expect(_line(Question.bestSource, r), ('המלצה של חבר', '5 מתוך 8', 'הפכו לתור'));
      expect(_line(Question.stops, r), ('לפני שביקשו לקבוע', '8', 'לקוחות'));
      expect(_line(Question.artists, r), ('הכי הרבה פניות למיכל לוי', '21', 'מתוך 38'));
      expect(_line(Question.styles, r), ('הכי מבוקש: קו דק', '11', 'מתוך 38'));
      expect(answerFor(Question.sources, r).lead, 'הכי הרבה פניות מגיעות מאינסטגרם: 19 מתוך 46.');
      expect(answerFor(Question.stops, r).lead, 'הכי הרבה לקוחות עוצרים לפני שביקשו לקבוע: 8 מתוך 22 שעצרו.');
    });

    test('with a handful of inquiries the answers state what is there and name no winner', () {
      final r = seedReport('few');
      expect(r.tooFew, isTrue);
      expect(_line(Question.sources, r), ('לא ידוע עדיין', '3', 'בלי מקור'));
      expect(_line(Question.bestSource, r), (notEnoughToKnow, null, null));
      expect(_line(Question.stops, r), (notEnoughToKnow, null, null));
      expect(_line(Question.artists, r), ('מיכל לוי, נועם דור', '2', 'הגיעו למקעקע'));
      expect(_line(Question.styles, r), ('קו דק, כיתוב', '2', 'ביקשו לקבוע'));
      expect([for (final q in Question.values) answerFor(q, r).concluded], everyElement(isFalse));
      expect(tooFewNotice(r), startsWith('עוד מוקדם להסיק מסקנות. עם 3 פניות'));
    });

    test('a tie names both, and three of a kind name nobody', () {
      final tie = seedReport('30d', (j) => ((j['sources'] as List)[1] as Map)['inquiries'] = 19);
      expect(_line(Question.sources, tie), ('אינסטגרם והמלצה של חבר, באותה מידה', '19', 'פניות לכל אחד'));
      final three = seedReport('30d', (j) {
        for (final i in [1, 2]) {
          ((j['sources'] as List)[i] as Map)['inquiries'] = 19;
        }
      });
      expect(answerFor(Question.sources, three).text, 'אין מקור שבולט מעל האחרים');
    });

    test('no source closes best until one has enough inquiries', () {
      final r = seedReport('30d', (j) => j['bestSource'] = null);
      expect(_line(Question.bestSource, r), ('אין עדיין מקור עם מספיק פניות', null, null));
      final (:compared, :tooFew) = sourcesByClosing(seedReport('30d'));
      expect([for (final s in compared) s.source], ['referral', 'instagram', 'tiktok'], reason: 'by the share that booked');
      expect(tooFew, ['גוגל', 'עברו ליד הסטודיו']);
    });

    test('a name that is not Hebrew keeps to itself inside a sentence', () {
      final r = seedReport('30d', (j) => ((j['artists'] as List).first as Map)['name'] = 'Dana Cohen');
      expect(answerFor(Question.artists, r).lead, 'הכי הרבה פניות ל\u2068Dana Cohen\u2069: 21 מתוך 38 שהגיעו למקעקע.');
      expect(artistName(r.artists.first), 'Dana Cohen');
    });

    test('those who wait for the studio or are still on the way are not counted as stopped', () {
      final r = seedReport('30d', (j) => j['stops'] = [
        {'stop': 'waiting_studio', 'count': 20},
        {'stop': 'in_progress', 'count': 9},
      ]);
      expect(answerFor(Question.stops, r).text, 'אף לקוח לא עצר בדרך');
      expect(stopDependsOnStudio('waiting_studio'), isTrue);
      expect(stopDependsOnStudio('left_waiting'), isTrue);
      expect(stopDependsOnStudio('no_request'), isFalse);
    });

    test('a word a newer server adds still reads as something', () {
      expect(sourceName('threads'), 'מקור אחר');
      expect(styleName('dotwork'), 'סגנון אחר');
      expect(stopName('somewhere_new'), 'עצרו במקום אחר');
      expect(unknownSourceNote(9), 'ל-9 פניות אין מקור ידוע.');
      expect(unknownSourceNote(1), 'לפנייה אחת אין מקור ידוע.');
    });
  });

  group('page', () {
    FakeAnalyticsRepository repo([String key = '30d']) => FakeAnalyticsRepository({
      AnalyticsPeriod.days30: seedReport(key),
      AnalyticsPeriod.days90: seedReport('90d'),
      AnalyticsPeriod.days365: seedReport('365d'),
    });

    testWidgets('opens on the number of inquiries, the journey and five answers, the sources open', (tester) async {
      await pumpAnalytics(tester, repo());
      expect(find.text('אנליטיקה'), findsOneWidget);
      expect(find.text('פניות חדשות'), findsOneWidget);
      expect(find.text('27 מהן קיבלו הצעת מחיר, ו-17 קבעו תור.'), findsOneWidget);
      expect(tester.widget<StepBars>(find.byType(StepBars)).steps, [
        ('פנו לסטודיו', 46),
        ('ביקשו לקבוע', 38),
        ('קיבלו הצעת מחיר', 27),
        ('שריינו מועד', 20),
        ('תור מאושר', 17),
      ]);
      expect(find.byType(AnswerRow), findsNWidgets(5));
      expect(find.text('הכי הרבה מאינסטגרם'), findsOneWidget);
      final bars = tester.widgetList<BarRow>(find.byType(BarRow)).toList();
      expect([for (final b in bars) (b.label, b.value, b.part)], [
        ('אינסטגרם', 19, 7),
        ('המלצה של חבר', 8, 5),
        ('טיקטוק', 6, 1),
        ('גוגל', 3, 1),
        ('עברו ליד הסטודיו', 1, 1),
        ('לא ידוע', 9, 2),
      ]);
      expect(find.text('ל-9 פניות אין מקור ידוע.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tap opens another answer in place and closes the one that was open', (tester) async {
      await pumpAnalytics(tester, repo());
      await _tap(tester, find.text('איפה לקוחות עוצרים'));
      final bars = tester.widgetList<BarRow>(find.byType(BarRow)).toList();
      expect(bars.first.label, 'כתבו ולא ביקשו לקבוע');
      expect(bars.first.strong, isTrue);
      expect(bars.where((b) => b.badge != null).map((b) => b.label), ['מחכים לתשובה מהסטודיו']);
      expect(find.text('אינסטגרם'), findsNothing);
      await _tap(tester, find.text('איפה לקוחות עוצרים'));
      expect(find.byType(BarRow), findsNothing);
    });

    testWidgets('the period is chosen at the top and the page loads it', (tester) async {
      final r = repo();
      await pumpAnalytics(tester, r);
      await tester.tap(find.text('30 הימים האחרונים'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('השנה האחרונה').last);
      await tester.pumpAndSettle();
      await settle(tester);
      expect(r.calls, ['inquiries 30d', 'inquiries 365d']);
      expect(find.text('512'), findsWidgets);
      expect(find.text('עברו ליד הסטודיו'), findsWidgets);
    });

    testWidgets('with three inquiries the page says it is early and names no winner', (tester) async {
      await pumpAnalytics(tester, repo('few'));
      expect(find.textContaining('עוד מוקדם להסיק מסקנות'), findsOneWidget);
      expect(find.text(notEnoughToKnow), findsNWidgets(2));
      expect(find.text('לא ידוע עדיין'), findsOneWidget);
      expect(button('קישורים למעקב'), findsOneWidget);
      expect(find.byType(BarRow), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('with no inquiries there are no questions, only what will show and the tracked links', (tester) async {
      await pumpAnalytics(tester, repo('empty'));
      expect(find.text('0'), findsOneWidget);
      expect(find.text('אף לקוח חדש לא כתב לסטודיו בתקופה הזו.'), findsOneWidget);
      expect(find.byType(AnswerRow), findsNothing);
      expect(find.byType(StepBars), findsNothing);
      expect(button('קישורים למעקב'), findsOneWidget);
    });

    testWidgets('the tracked links copy a link per place', (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await pumpAnalytics(tester, repo());
      await _tap(tester, button('קישורים למעקב'));
      expect(find.text('לביו של האינסטגרם'), findsOneWidget);
      expect(find.text('לפרופיל העסק בגוגל'), findsOneWidget);
      await tester.tap(button('העתקה').first);
      await tester.pump();
      expect(copied.single, startsWith('https://wa.me/972501234567?text='));
      expect(Uri.parse(copied.single).queryParameters['text'], 'היי, הגעתי מהאינסטגרם');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('without the studio number the links say so and offer nothing to copy', (tester) async {
      final r = repo()..links = seedLinks(withPhone: false);
      await pumpAnalytics(tester, r);
      await _tap(tester, button('קישורים למעקב'));
      expect(find.textContaining('לא הצלחנו לקרוא את מספר הוואטסאפ'), findsOneWidget);
      expect(button('העתקה'), findsNothing);
    });

    group('on a computer', () {
      const window = Size(1440, 900);
      List<BarTableRow> bars(WidgetTester tester) => tester.widget<BarTable>(find.byType(BarTable)).rows;

      testWidgets('the picked question stands beside the list', (tester) async {
        await pumpAnalytics(tester, repo(), size: const Size(1280, 800));
        expect(find.byType(DeskAnswerRow), findsNWidgets(5));
        expect(find.text('הכי הרבה פניות מגיעות מאינסטגרם: 19 מתוך 46.'), findsOneWidget);
        expect([for (final b in bars(tester)) (b.label, b.value, b.part, b.figures.join(' '))], [
          ('אינסטגרם', 19, 7, '19 7'),
          ('המלצה של חבר', 8, 5, '8 5'),
          ('טיקטוק', 6, 1, '6 1'),
          ('גוגל', 3, 1, '3 1'),
          ('עברו ליד הסטודיו', 1, 1, '1 1'),
          ('לא ידוע', 9, 2, '9 2'),
        ]);
        await tester.tap(find.text('סגנונות'));
        await tester.pumpAndSettle();
        expect(find.text('הסגנון המבוקש ביותר הוא קו דק: 11 מתוך 38 שביקשו לקבוע.'), findsOneWidget);
        expect([for (final b in bars(tester)) b.label], ['קו דק', 'כיתוב', 'ריאליזם', 'מסורתי', 'גיאומטרי', 'סגנון אחר', 'לא צוין']);
        expect(tester.widget<DeskAnswerRow>(find.widgetWithText(DeskAnswerRow, 'סגנונות')).selected, isTrue);
        expect(tester.takeException(), isNull);
      });

      testWidgets('one press changes the period; the last numbers wait dimmed until the new ones come', (tester) async {
        final r = repo();
        await pumpAnalytics(tester, r, size: window);
        r.hold = Completer<void>();
        await tester.tap(find.text('השנה האחרונה'), warnIfMissed: false);
        await settle(tester);
        expect(r.calls, ['inquiries 30d', 'inquiries 365d']);
        expect(find.text('46'), findsWidgets);
        expect(find.byType(AppSpinner), findsOneWidget);
        r.hold!.complete();
        await settle(tester);
        expect(find.text('512'), findsWidgets);
        expect(find.byType(AppSpinner), findsNothing);
      });

      testWidgets('a period that fails to load does not show the numbers of another', (tester) async {
        final r = repo();
        await pumpAnalytics(tester, r, size: window);
        r.failWith = AppError.network;
        await tester.tap(find.text('90 הימים האחרונים'), warnIfMissed: false);
        await settle(tester);
        expect(find.text('לא הצלחנו לטעון את האנליטיקה'), findsOneWidget);
        expect(find.text('46'), findsNothing);
        r.failWith = null;
        await tester.tap(button('ניסיון חוזר'));
        await settle(tester);
        expect(find.text('131'), findsWidgets);
        expect(find.text('לא הצלחנו לטעון את האנליטיקה'), findsNothing);
      });

      testWidgets('a failed refresh says so over the numbers it keeps', (tester) async {
        final r = repo();
        final container = await pumpAnalytics(tester, r, size: window);
        r.failWith = AppError.network;
        await container.read(analyticsProvider.notifier).refresh();
        await settle(tester);
        expect(find.text('אין חיבור לשרת. מוצגים הנתונים האחרונים שנטענו.'), findsOneWidget);
        expect(find.text('46'), findsWidgets);
      });

      testWidgets('a stop is pointed at only when the answer names it', (tester) async {
        await pumpAnalytics(tester, repo(), size: window);
        await tester.tap(find.text('איפה לקוחות עוצרים'));
        await tester.pumpAndSettle();
        expect([for (final b in bars(tester)) if (b.strong) b.label], ['כתבו ולא ביקשו לקבוע']);
        expect([for (final b in bars(tester)) if (b.badge != null) b.label], ['מחכים לתשובה מהסטודיו']);

      });

      testWidgets('no stop is pointed at when two are alike', (tester) async {
        final tie = seedReport('30d', (j) => ((j['stops'] as List)[1] as Map)['count'] = 8);
        await pumpAnalytics(tester, FakeAnalyticsRepository({AnalyticsPeriod.days30: tie}), size: window);
        await tester.tap(find.text('איפה לקוחות עוצרים'));
        await tester.pumpAndSettle();
        expect(find.text('בכמה מקומות, באותה מידה'), findsOneWidget);
        expect(bars(tester).where((b) => b.strong), isEmpty);
      });

      testWidgets('with no inquiries there is one card, with the tracked links', (tester) async {
        await pumpAnalytics(tester, repo('empty'), size: window);
        expect(find.text('אף לקוח חדש לא כתב לסטודיו בתקופה הזו'), findsOneWidget);
        expect(find.byType(DeskAnswerRow), findsNothing);
        await tester.tap(button('קישורים למעקב'));
        await tester.pumpAndSettle();
        expect(button('העתקה'), findsNWidgets(5));
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
        addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
        await tester.tap(find.text('לביו של הטיקטוק'));
        await settle(tester);
        expect(find.text('הקישור של טיקטוק הועתק'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
      });

      testWidgets('while it loads the page has its names and no numbers', (tester) async {
        final r = repo()..hold = Completer<void>();
        await pumpAnalytics(tester, r, size: window);
        expect(find.text('ביקשו לקבוע'), findsOneWidget);
        expect(find.byType(DeskAnswerRow), findsNWidgets(5));
        expect(find.byType(AppSkeleton), findsWidgets);
        expect(find.text('0'), findsNothing);
        r.hold!.complete();
        await settle(tester);
        expect(find.text('46'), findsWidgets);
      });

      testWidgets('a member who is not an admin sees no periods and loads nothing', (tester) async {
        final r = repo();
        await pumpAnalytics(tester, r, admin: false, size: window);
        expect(find.text('המסך הזה פתוח למנהלים'), findsOneWidget);
        expect(find.byType(AppSegmentedControl), findsNothing);
        expect(r.calls, isEmpty);
      });

      for (final size in const [Size(1024, 700), Size(1100, 700), Size(1280, 700), Size(1920, 1080)]) {
        testWidgets('long names and large numbers hold at ${size.width.toInt()}', (tester) async {
          final long = seedReport('90d', (j) {
            j['inquiries'] = 12480;
            j['journey'] = {'asked': 9106, 'quoted': 6240, 'reserved': 4118, 'booked': 3905};
            for (final s in (j['sources'] as List).cast<Map<String, dynamic>>()) {
              s['inquiries'] = (s['inquiries'] as int) * 100;
              s['booked'] = (s['booked'] as int) * 100;
            }
            ((j['artists'] as List).first as Map)['name'] = 'Alexandria Montgomery-Featherstonehaugh';
          });
          await pumpAnalytics(tester, FakeAnalyticsRepository({AnalyticsPeriod.days30: long}), size: size, theme: AppTheme.dark);
          expect(tester.takeException(), isNull);
          for (final q in Question.values) {
            await _tap(tester, find.widgetWithText(DeskAnswerRow, questionTitle(q)));
            expect(tester.takeException(), isNull, reason: questionTitle(q));
          }
        });
      }
    });

    testWidgets('a member who is not an admin is told the page is not theirs, and nothing is loaded', (tester) async {
      final r = repo();
      await pumpAnalytics(tester, r, admin: false);
      expect(find.text('המסך הזה פתוח למנהלים'), findsOneWidget);
      expect(r.calls, isEmpty);
    });

    testWidgets('a failed load offers a retry; a failed refresh keeps what was shown', (tester) async {
      final r = repo()..failWith = AppError.network;
      final container = await pumpAnalytics(tester, r);
      expect(find.text('לא הצלחנו לטעון את האנליטיקה'), findsOneWidget);
      r.failWith = null;
      await tester.tap(button('ניסיון חוזר'));
      await settle(tester);
      expect(find.text('46'), findsWidgets);
      r.failWith = AppError.network;
      await container.read(analyticsProvider.notifier).refresh();
      await settle(tester);
      expect(find.text('אין חיבור לשרת. מוצגים הנתונים האחרונים שנטענו.'), findsOneWidget);
      expect(find.text('46'), findsWidgets);
    });

    testWidgets('fits a narrow phone, in the dark theme, with every answer opened', (tester) async {
      await pumpAnalytics(tester, repo('90d'), theme: AppTheme.dark, size: const Size(360, 780));
      expect(tester.takeException(), isNull);
      for (final title in ['איזה מקור נסגר הכי טוב', 'מקעקעים', 'סגנונות']) {
        await _tap(tester, find.text(title));
        expect(tester.takeException(), isNull, reason: title);
      }
    });
  });
}
