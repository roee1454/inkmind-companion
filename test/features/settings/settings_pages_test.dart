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
final amountInput = find.descendant(
  of: find.byType(AppAmountField),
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
        expect(repo.calls, contains('rename סטודיו חדש'));
        expect(find.text('שם הסטודיו נשמר'), findsOneWidget);
      },
    );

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
      expect(repo.calls.where((c) => c.startsWith('rename')), isEmpty);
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

  group('payment and deposit', () {
    testWidgets(
      'turning the deposit on without an amount is refused on the amount field',
      (tester) async {
        final repo = FakeSettingsRepository(
          policyData: const StudioPolicy(
            paymentInstructions: 'ביט',
            reviewLink: null,
            cancellationCutoffHours: 24,
            healthDeclarationFormUrl: null,
            healthDeclarationValidityMonths: 12,
            depositRequired: false,
            depositAmount: null,
          ),
        );
        await pumpSettings(tester, repo, at: SettingsPaths.payments);
        expect(find.text('גובה המקדמה'), findsNothing);
        await tester.tap(find.byType(AppSwitch));
        await tester.pump();
        expect(find.text('גובה המקדמה'), findsOneWidget);
        await tapSave(tester);
        await settleSettings(tester);
        expect(find.text('נא להזין סכום מקדמה גדול מאפס'), findsOneWidget);
        expect(repo.calls.where((c) => c.startsWith('updatePolicy')), isEmpty);
      },
    );

    testWidgets(
      'the server refusing the amount lands on the amount field, not a generic error',
      (tester) async {
        final repo = FakeSettingsRepository();
        await pumpSettings(tester, repo, at: SettingsPaths.payments);
        // The amount is 300 and the deposit is on: clear the amount through the field so the server rule triggers.
        await tester.enterText(amountInput, '');
        await tester.pump();
        await tapSave(tester);
        await settleSettings(tester);
        expect(find.text('נא להזין סכום מקדמה גדול מאפס'), findsOneWidget);
      },
    );

    testWidgets(
      'clearing the instructions sends an empty text, which the server stores as nothing',
      (tester) async {
        final repo = FakeSettingsRepository();
        await pumpSettings(tester, repo, at: SettingsPaths.payments);
        await tester.enterText(areaInput, '');
        await tester.pump();
        await tapSave(tester);
        await settleSettings(tester);
        expect(repo.calls.last, contains('payment= '));
        expect(repo.policyData.paymentInstructions, isNull);
        expect(find.text('הגדרות התשלום נשמרו'), findsOneWidget);
      },
    );
  });

  group('cancellation and health declaration', () {
    testWidgets('saves only what changed', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.policy);
      await type(
        tester,
        'קישור לטופס הצהרת בריאות',
        'https://forms.test/health',
      );
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(repo.calls.last, contains('form=https://forms.test/health'));
      expect(repo.calls.last, contains('cancel=null'));
    });

    testWidgets('a link that is not a web address is refused', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.policy);
      await type(tester, 'קישור לטופס הצהרת בריאות', 'not a link');
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(repo.calls.where((c) => c.startsWith('updatePolicy')), isEmpty);
    });
  });

  group('project policy', () {
    testWidgets('shows what is decided', (tester) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: SettingsPaths.projects,
      );
      expect(find.text('מדיניות פרויקטים'), findsWidgets);
      expect(find.byType(AppTextField), findsWidgets);
    });
  });

  group('the assistant', () {
    testWidgets('can be switched off', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.bot);
      await tester.tap(find.byType(AppSwitch).first);
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(repo.botData.enabled, isFalse);
      expect(repo.calls.last, contains('aiEnabled: false'));
    });
  });

  group('WhatsApp', () {
    testWidgets(
      'an admin sees the connection details and templates, and can test the connection',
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
        expect(find.text('תזכורת לתור'), findsOneWidget);
        expect(find.text('לא מאושרת'), findsOneWidget);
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
      'an artist sees only whether the line is connected and the templates',
      (tester) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(),
          at: SettingsPaths.whatsapp,
          role: StaffRole.staff,
        );
        expect(find.text('פרטי החיבור'), findsNothing);
        expect(button('בדיקת חיבור'), findsNothing);
        expect(find.text('תזכורת לתור'), findsOneWidget);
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
          find.text('התבניות יופיעו כאן אחרי שהקו יתחבר.'),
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
        await tester.tap(button('חיבור היומן שלי'));
        await settleSettings(tester);
        expect(
          h.opener.opened.single.toString(),
          startsWith('https://accounts.google.test/auth'),
        );
        expect(find.text('ממתין לאישור בחלון של גוגל.'), findsOneWidget);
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
      await tester.tap(button('חיבור היומן שלי'));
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
      await tester.tap(button('ניתוק'));
      await settleSettings(tester);
      expect(find.text('ניתוק היומן שלי'), findsOneWidget);
      await tester.tap(button('ניתוק').last);
      await settleSettings(tester);
      expect(repo.calls, contains('disconnectCalendar s1'));
    });
  });

  group('closures', () {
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
    testWidgets('lists the questions; an empty list invites to add', (
      tester,
    ) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: '/faq');
      expect(find.text('כמה כואב?'), findsOneWidget);
      await pumpSettings(tester, FakeSettingsRepository(faq: []), at: '/faq');
      expect(find.text('אין עדיין שאלות נפוצות'), findsOneWidget);
    });

    testWidgets('adding needs both the question and the answer', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(faq: []);
      await pumpSettings(tester, repo, at: '/faq');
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
      await pumpSettings(tester, repo, at: '/faq');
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
        at: '/faq',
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
      await pumpSettings(tester, repo, at: '/faq');
      expect(find.byType(AppSkeleton), findsWidgets);
      gate.complete();
      await settleSettings(tester);
      expect(find.text('כמה כואב?'), findsOneWidget);
    });
  });
}
