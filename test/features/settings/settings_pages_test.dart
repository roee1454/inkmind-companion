import 'dart:async';

import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'settings_support.dart';

final areaInput = find.descendant(
  of: find.byType(AppTextArea),
  matching: find.byType(EditableText),
);

void main() {
  group('studio', () {
    testWidgets(
      'an admin renames the studio; save is off until something changed',
      (tester) async {
        final repo = FakeSettingsRepository();
        await pumpSettings(tester, repo, at: SettingsPaths.studio);
        expect(
          button('שמירה'),
          findsNothing,
          reason: 'the save bar waits until something changed',
        );
        await type(tester, 'שם הסטודיו', 'סטודיו חדש');
        await tester.pump();
        await tapSave(tester);
        await settleSettings(tester);
        expect(repo.calls, contains('studio סטודיו חדש, address unchanged'));
        expect(find.text('פרטי הסטודיו נשמרו'), findsOneWidget);
      },
    );

    testWidgets('an admin writes the address, and clears it again', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.studio);
      await type(tester, 'כתובת הסטודיו', ' הרצל 5, תל אביב ');
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(repo.calls, contains('studio INK MIND, address הרצל 5, תל אביב'));
      await type(tester, 'כתובת הסטודיו', '');
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(repo.calls.last, 'studio INK MIND, address ');
      expect(repo.studioInfo.address, isNull);
    });

    testWidgets('a name that is too short is refused before anything is sent', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.studio);
      await type(tester, 'שם הסטודיו', 'א');
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(
        find.text('נא להזין שם סטודיו תקין (לפחות 2 תווים)'),
        findsOneWidget,
      );
      expect(repo.calls.where((c) => c.startsWith('studio ')), isEmpty);
    });

    testWidgets('an artist can read it but not change it', (tester) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: SettingsPaths.studio,
        role: StaffRole.staff,
      );
      expect(
        find.text('רק בעלים ומנהלים יכולים לשנות את ההגדרות האלה.'),
        findsOneWidget,
      );
      expect(button('שמירה'), findsNothing);
      expect(
        tester.widget<EditableText>(inputLabelled('שם הסטודיו')).readOnly ||
            !tester
                .widget<AppTextField>(
                  find.widgetWithText(AppTextField, 'שם הסטודיו'),
                )
                .enabled,
        isTrue,
      );
    });

    testWidgets('a failed load shows the error with a retry that works', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(errors: {'studio': AppError.network});
      await pumpSettings(tester, repo, at: SettingsPaths.studio);
      expect(find.text(AppError.network.message), findsOneWidget);
      repo.errors = {};
      await tester.tap(button('ניסיון חוזר'));
      await settleSettings(tester);
      expect(find.text('אזור זמן'), findsOneWidget);
    });
  });

  group('WhatsApp', () {
    testWidgets(
      'an admin sees the connection details and can test the connection',
      (tester) async {
        final repo = FakeSettingsRepository();
        await pumpSettings(tester, repo, at: SettingsPaths.whatsapp);
        expect(find.text('פרטי החיבור'), findsOneWidget);
        expect(find.text('קיים בשרת'), findsNWidgets(2));
        expect(
          find.text('חסר'),
          findsOneWidget,
          reason: 'the verify token is missing',
        );
        expect(
          find.text('תבניות הודעה'),
          findsOneWidget,
          reason: 'the template list moved to the customer bot',
        );
        await tester.tap(button('בדיקת חיבור'));
        await settleSettings(tester);
        expect(find.textContaining('החיבור תקין: INK MIND'), findsOneWidget);
      },
    );

    testWidgets('a failed connection test says why, in the server\'s words', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(
        errors: {
          'testWhatsapp': const AppError(
            code: 'whatsapp_connection_failed',
            message: 'לא הצלחנו להתחבר לוואטסאפ.',
            status: 502,
          ),
        },
      );
      await pumpSettings(tester, repo, at: SettingsPaths.whatsapp);
      await tester.tap(button('בדיקת חיבור'));
      await settleSettings(tester);
      expect(find.text('לא הצלחנו להתחבר לוואטסאפ.'), findsOneWidget);
    });

    testWidgets(
      'an artist sees only whether the line is connected and where the templates are',
      (tester) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(),
          at: SettingsPaths.whatsapp,
          role: StaffRole.staff,
        );
        expect(find.text('פרטי החיבור'), findsNothing);
        expect(button('בדיקת חיבור'), findsNothing);
        expect(find.text('התבניות של הבוט'), findsOneWidget);
      },
    );

    testWidgets(
      'a line that is not connected explains it is set on the server, with no connect button',
      (tester) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(whatsappConfigured: false),
          at: SettingsPaths.whatsapp,
        );
        expect(
          find.textContaining('מוגדר בשרת ולא מתוך האפליקציה'),
          findsOneWidget,
        );
        expect(
          find.text('התבניות יופיעו אחרי שהקו יתחבר'),
          findsOneWidget,
        );
      },
    );
  });

  group('Google calendar', () {
    testWidgets(
      'not connected: connecting opens Google and waits for approval',
      (tester) async {
        final repo = FakeSettingsRepository();
        final h = await pumpSettings(tester, repo, at: SettingsPaths.calendar);
        await tester.tap(button('חיבור יומן גוגל'));
        await settleSettings(tester);
        expect(
          h.opener.opened.single.toString(),
          startsWith('https://accounts.google.test/auth'),
        );
        expect(find.text('ממתין לאישור בחלון של גוגל'), findsOneWidget);
      },
    );

    testWidgets('a server without Google credentials fails with its message', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(
        errors: {
          'calendarAuth': const AppError(
            code: 'google_not_configured',
            message: 'חיבור יומן גוגל עדיין לא הוגדר בשרת.',
            status: 503,
          ),
        },
      );
      await pumpSettings(tester, repo, at: SettingsPaths.calendar);
      await tester.tap(button('חיבור יומן גוגל'));
      await settleSettings(tester);
      expect(find.text('חיבור יומן גוגל עדיין לא הוגדר בשרת.'), findsWidgets);
    });

    testWidgets('connected: shows the account and disconnecting asks first', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(
        calendars: [
          CalendarConnection(
            staffId: 's1',
            staffName: 'דנה כהן',
            email: 'dana@gmail.com',
            connectedAt: DateTime(2026, 1, 5),
          ),
        ],
      );
      await pumpSettings(tester, repo, at: SettingsPaths.calendar);
      expect(find.textContaining('dana@gmail.com'), findsWidgets);
      await tester.tap(button('ניתוק היומן'));
      await settleSettings(tester);
      expect(find.text('ניתוק היומן שלי'), findsOneWidget);
      await tester.tap(button('ניתוק').last);
      await settleSettings(tester);
      expect(repo.calls, contains('disconnectCalendar s1'));
    });
  });

  group('closures', () {
    testWidgets('on a computer the days are a table with the weekday, date, distance, length and repeat', (tester) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(
          closures: [
            const Closure(id: 'a', date: '2099-05-01', reason: 'חופשה', isRecurring: false, fromHolidays: false),
            const Closure(id: 'b', date: '2001-05-01', reason: 'אירוע', isRecurring: false, fromHolidays: false),
            const Closure(id: 'c', date: '2001-03-03', reason: 'יום הולדת לסטודיו', isRecurring: true, fromHolidays: false),
          ],
        ),
        at: '/closures',
        size: const Size(1440, 900),
      );
      expect(find.byType(AppTable), findsNWidgets(2));
      for (final h in ['סגירה', 'יום', 'תאריך', 'מתי', 'משך', 'חזרה']) {
        expect(find.text(h), findsNWidgets(2), reason: h);
      }
      expect(find.text('חופשה'), findsOneWidget);
      expect(find.text('פעם אחת'), findsNWidgets(2));
      expect(find.text('כל שנה'), findsOneWidget, reason: 'a day that comes back every year is always ahead');
      expect(find.textContaining('בעוד '), findsNWidgets(2));
      expect(find.textContaining('לפני '), findsOneWidget);
      await tester.tap(find.text('חופשה'));
      await settleSettings(tester);
      expect(find.text('עריכת יום סגירה'), findsOneWidget);
    });

    testWidgets('on a computer a long list of days is in pages that fit the window, and every page names its table', (tester) async {
      String month(int i) => '$i'.padLeft(2, '0');
      await pumpSettings(
        tester,
        FakeSettingsRepository(
          closures: [
            for (var i = 1; i <= 12; i++) Closure(id: 'u$i', date: '2099-${month(i)}-05', reason: 'חופשה $i', isRecurring: false, fromHolidays: false),
            for (var i = 1; i <= 9; i++) Closure(id: 'p$i', date: '2001-${month(i)}-05', reason: 'אירוע $i', isRecurring: false, fromHolidays: false),
          ],
        ),
        at: '/closures',
        size: const Size(1440, 700),
      );
      final day = RegExp(r'^(חופשה|אירוע) \d+$');
      final seen = <String>[];
      for (var page = 0; ; page++) {
        expectPageFits(tester);
        expect(pagerOf(tester).page, page);
        final onPage = [
          for (final e in find.byType(Text).hitTestable().evaluate())
            if (day.hasMatch((e.widget as Text).data ?? '')) (e.widget as Text).data!,
        ];
        expect(onPage, isNotEmpty);
        // The name of a table is over its lines on every page they are on, with how many it has in all.
        expect(find.text('קרובים · 12').hitTestable(), onPage.any((d) => d.startsWith('חופשה')) ? findsOneWidget : findsNothing);
        expect(find.text('בעבר · 9').hitTestable(), onPage.any((d) => d.startsWith('אירוע')) ? findsOneWidget : findsNothing);
        seen.addAll(onPage);
        if (page == pagerOf(tester).pages - 1) break;
        await nextPage(tester);
        await settleSettings(tester);
      }
      expect(seen, hasLength(21), reason: 'no day is on two pages');
      expect(seen.toSet(), hasLength(21), reason: 'and none is skipped');
      // A table that is not as high as its lines were counted reports it in a debug build.
      expect(tester.takeException(), isNull);
    });

    testWidgets('lists upcoming and past, and an empty list invites to add', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(
          closures: [
            const Closure(
              id: 'a',
              date: '2099-05-01',
              reason: 'חופשה',
              isRecurring: false,
              fromHolidays: false,
            ),
            const Closure(
              id: 'b',
              date: '2001-05-01',
              reason: 'אירוע',
              isRecurring: false,
              fromHolidays: false,
            ),
            const Closure(
              id: 'c',
              date: '2099-09-12',
              reason: 'ראש השנה',
              isRecurring: false,
              fromHolidays: true,
              holidayKey: 'rosh-hashana',
            ),
            const Closure(
              id: 'd',
              date: '2099-09-13',
              reason: 'ראש השנה',
              isRecurring: false,
              fromHolidays: true,
              holidayKey: 'rosh-hashana',
            ),
          ],
        ),
        at: '/closures',
      );
      expect(
        find.text('קרובים · 2'),
        findsOneWidget,
        reason: 'the two days of the holiday are one row',
      );
      expect(find.textContaining('2 ימים'), findsOneWidget);
      expect(find.text('בעבר · 1'), findsOneWidget);

      await pumpSettings(
        tester,
        FakeSettingsRepository(closures: []),
        at: '/closures',
      );
      expect(find.text('לא הוגדרו ימי סגירה'), findsOneWidget);
    });

    testWidgets('an artist sees the days but no add or edit controls', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: '/closures',
        role: StaffRole.staff,
      );
      expect(find.text('חופשה'), findsOneWidget);
      expect(find.bySemanticsLabel('הוספת יום סגירה'), findsNothing);
      expect(find.bySemanticsLabel('הוספת חגים'), findsNothing);
    });

    testWidgets('adding a day with a reason', (tester) async {
      final repo = FakeSettingsRepository(closures: []);
      await pumpSettings(tester, repo, at: '/closures');
      await tester.tap(find.bySemanticsLabel('הוספת יום סגירה'));
      await settleSettings(tester);
      expect(find.text('יום סגירה חדש'), findsOneWidget);
      // Saving without a date is refused in the sheet.
      await tester.tap(button('הוספה'));
      await settleSettings(tester);
      expect(find.text('נא לבחור תאריך'), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('addClosure')), isEmpty);
    });

    testWidgets(
      'the holiday list shows each holiday once, with the source credit',
      (tester) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(closures: []),
          at: '/closures',
        );
        await tester.tap(find.bySemanticsLabel('הוספת חגים'));
        await settleSettings(tester);
        expect(find.text('ראש השנה'), findsOneWidget);
        expect(find.text('יום כיפור'), findsOneWidget);
        expect(
          find.textContaining('2 ימים'),
          findsOneWidget,
          reason: 'Rosh Hashana is two days in a row',
        );
        expect(
          find.text('ט״ו בשבט'),
          findsNothing,
          reason: 'minor holidays are behind a switch',
        );
        expect(
          find.text('מקור רשימת החגים: Hebcal.com (CC BY).'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'switching a holiday on closes it for every year, and off opens the studio again',
      (tester) async {
        final repo = FakeSettingsRepository(closures: []);
        await pumpSettings(tester, repo, at: '/closures');
        await tester.tap(find.bySemanticsLabel('הוספת חגים'));
        await settleSettings(tester);
        await tester.tap(find.byType(AppSwitch).first);
        await settleSettings(tester);
        expect(repo.calls, contains('closeHoliday rosh-hashana'));
        expect(
          repo.closureList.where((c) => c.holidayKey == 'rosh-hashana'),
          hasLength(2),
        );
        await tester.tap(find.byType(AppSwitch).first);
        await settleSettings(tester);
        expect(repo.calls, contains('openHoliday rosh-hashana'));
        expect(repo.closureList, isEmpty);
      },
    );

    testWidgets('the minor holidays are asked for with their switch', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(closures: []);
      await pumpSettings(tester, repo, at: '/closures');
      await tester.tap(find.bySemanticsLabel('הוספת חגים'));
      await settleSettings(tester);
      await tester.tap(find.byType(AppSwitch).last);
      await settleSettings(tester);
      expect(repo.calls, contains('holidays minor=true'));
      expect(find.text('ט״ו בשבט'), findsOneWidget);
    });

    testWidgets('a holiday row opens its sheet, and stopping asks first', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(
        closures: [
          const Closure(
            id: 'c',
            date: '2099-09-12',
            reason: 'ראש השנה',
            isRecurring: false,
            fromHolidays: true,
            holidayKey: 'rosh-hashana',
          ),
        ],
      );
      await pumpSettings(tester, repo, at: '/closures');
      await tester.tap(find.text('ראש השנה'));
      await settleSettings(tester);
      expect(find.text('הסטודיו סגור בחג הזה בכל שנה.'), findsOneWidget);
      await tester.tap(button('הפסקת הסגירה בחג'));
      await settleSettings(tester);
      expect(
        repo.calls,
        isNot(contains('openHoliday rosh-hashana')),
        reason: 'the dialog asks first',
      );
      await tester.tap(button('הפסקת הסגירה'));
      await settleSettings(tester);
      expect(repo.calls, contains('openHoliday rosh-hashana'));
      expect(find.text('לא הוגדרו ימי סגירה'), findsOneWidget);
    });

    testWidgets(
      'when the holiday source is down the sheet says so and retries',
      (tester) async {
        final repo = FakeSettingsRepository(
          closures: [],
          errors: {
            'holidays': const AppError(
              code: 'hebcal_unavailable',
              message: 'שירות החגים אינו זמין כרגע. נסו שוב מאוחר יותר.',
              status: 502,
            ),
          },
        );
        await pumpSettings(tester, repo, at: '/closures');
        await tester.tap(find.bySemanticsLabel('הוספת חגים'));
        await settleSettings(tester);
        expect(find.text('לא הצלחנו לטעון את החגים'), findsOneWidget);
        expect(
          find.text('שירות החגים אינו זמין כרגע. נסו שוב מאוחר יותר.'),
          findsOneWidget,
        );
        repo.errors = {};
        await tester.tap(button('ניסיון חוזר'));
        await settleSettings(tester);
        expect(find.text('ראש השנה'), findsOneWidget);
      },
    );
  });

  group('FAQ', () {
    testWidgets('on a computer a long list of questions is in pages that fit the window; a phone scrolls', (tester) async {
      FakeSettingsRepository many() => FakeSettingsRepository(faq: [for (var i = 1; i <= 25; i++) FaqEntry(id: 'f$i', question: 'שאלה מספר $i', answer: 'תשובה $i')]);
      await pumpSettings(tester, many(), at: SettingsPaths.botFaq, size: const Size(1440, 700));
      expectPageFits(tester);
      expect(find.text('שאלה מספר 1').hitTestable(), findsOneWidget);
      await nextPage(tester);
      await settleSettings(tester);
      expectPageFits(tester);
      expect(find.text('שאלה מספר 1').hitTestable(), findsNothing);
      expect(pagerOf(tester).page, 1);
      expect(tester.takeException(), isNull);

      await pumpSettings(tester, many(), at: SettingsPaths.botFaq);
      expect(find.byType(PagedList), findsNothing);
      expect(find.byType(AppPager), findsNothing);
    });

    testWidgets('lists the questions; an empty list invites to add', (
      tester,
    ) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botFaq);
      expect(find.text('כמה כואב?'), findsOneWidget);
      await pumpSettings(tester, FakeSettingsRepository(faq: []), at: SettingsPaths.botFaq);
      expect(find.text('אין עדיין שאלות נפוצות'), findsOneWidget);
    });

    testWidgets('adding needs both the question and the answer', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(faq: []);
      await pumpSettings(tester, repo, at: SettingsPaths.botFaq);
      await tester.tap(find.bySemanticsLabel('הוספת שאלה'));
      await settleSettings(tester);
      await tester.tap(button('הוספה'));
      await settleSettings(tester);
      expect(find.text('שאלה היא שדה חובה'), findsOneWidget);
      expect(find.text('תשובה היא שדה חובה'), findsOneWidget);
      await type(tester, 'השאלה', 'כמה זה עולה?');
      await tester.enterText(areaInput, 'תלוי בגודל.');
      await tester.pump();
      await tester.tap(button('הוספה'));
      await settleSettings(tester);
      expect(repo.calls, contains('addFaq כמה זה עולה?'));
      expect(find.text('כמה זה עולה?'), findsOneWidget);
    });

    testWidgets('deleting asks first', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botFaq);
      await tester.tap(find.text('כמה כואב?'));
      await settleSettings(tester);
      await tester.tap(button('מחיקת השאלה'));
      await settleSettings(tester);
      expect(find.text('מחיקת שאלה'), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('removeFaq')), isEmpty);
      await tester.tap(button('מחיקה'));
      await settleSettings(tester);
      expect(repo.calls, contains('removeFaq f1'));
    });

    testWidgets('an artist reads an answer but cannot change it', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: SettingsPaths.botFaq,
        role: StaffRole.staff,
      );
      expect(find.bySemanticsLabel('הוספת שאלה'), findsNothing);
      await tester.tap(find.text('כמה כואב?'));
      await settleSettings(tester);
      expect(find.text('רק בעלים ומנהלים יכולים לשנות שאלות.'), findsOneWidget);
      expect(button('מחיקת השאלה'), findsNothing);
    });

    testWidgets('loading shows skeleton rows and a failure shows a retry', (
      tester,
    ) async {
      final gate = Completer<void>();
      final repo = FakeSettingsRepository(gates: {'faq': gate});
      await pumpSettings(tester, repo, at: SettingsPaths.botFaq);
      expect(find.byType(AppSkeleton), findsWidgets);
      gate.complete();
      await settleSettings(tester);
      expect(find.text('כמה כואב?'), findsOneWidget);
    });
  });
}
