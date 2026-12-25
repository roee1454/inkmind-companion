import 'package:companion/core/auth/session.dart';
import 'package:companion/features/settings/data/customer_bot_models.dart';
import 'package:companion/features/settings/logic/customer_bot_format.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/team/widgets/team_sheet.dart';
import 'package:companion/features/settings/widgets/bot_desk.dart' show BotTextLine;
import 'package:companion/ui/ui.dart' show AppButton, AppPager, AppSegmentedControl, AppSwitch, PagedList, StatusBadge;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'settings_support.dart';

/// The one field of the open sheet.
final sheetInput = find.descendant(
  of: find.byType(TeamSheetFrame),
  matching: find.byType(EditableText),
);

/// Opens the row titled [title] (scrolling to it first) and lets its sheet come up.
Future<void> openRow(WidgetTester tester, String title) async {
  final target = find.text(title).first;
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await settleSettings(tester);
}

/// Presses the sheet's save button.
Future<void> saveSheet(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(TeamSheetFrame),
      matching: find.widgetWithText(AppButton, 'שמירה'),
    ),
  );
  await settleSettings(tester);
}

void main() {
  group('the helpers', () {
    test('whole numbers accept thousands separators and nothing else', () {
      expect(parseWhole('1,250'), 1250);
      expect(parseWhole(' 7 '), 7);
      expect(parseWhole('7.5'), isNull);
      expect(parseWhole(''), isNull);
    });

    test('a placeholder the text does not take is reported', () {
      expect(
        unknownPlaceholders('שלום {name}, בעוד {hoursLeft} שעות', [
          'hoursLeft',
        ]),
        ['name'],
      );
      expect(unknownPlaceholders('{date} {time}', ['date', 'time']), isEmpty);
    });
  });

  group('the hub', () {
    testWidgets(
      'shows the level, the seven steps and the background, with no save bar',
      (tester) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(),
          at: SettingsPaths.customerBot,
        );
        expect(find.text('רמת הבוט'), findsOneWidget);
        expect(find.text('בפיקוח'), findsOneWidget);
        expect(find.text('1. פנייה ושאלות'), findsOneWidget);
        expect(button('שמירה'), findsNothing);
        await tester.scrollUntilVisible(
          find.text('כל ההודעות והתבניות'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('תזכורות לצוות'), findsOneWidget);
      },
    );

    testWidgets('an artist can read it but not change it', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(
        tester,
        repo,
        at: SettingsPaths.customerBot,
        role: StaffRole.staff,
      );
      expect(
        find.text('לצפייה בלבד. רק בעלים ומנהלים משנים.'),
        findsOneWidget,
      );
      await tester.tap(find.text('כבוי'));
      await settleSettings(tester);
      expect(
        repo.calls.where((c) => c.startsWith('updateCustomerBot')),
        isEmpty,
      );
    });

    testWidgets('switching the bot off saves at once and sends only the level', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.customerBot);
      await tester.tap(find.text('כבוי'));
      await settleSettings(tester);
      expect(repo.calls.last, 'updateCustomerBot {botLevel: off}');
      expect(repo.customerBotData.level, BotLevel.off);
      expect(find.text('נשמר'), findsOneWidget);
    });

    testWidgets('the bot carrying on past an unknown question is a switch on the staff reminders page', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botStaff);
      expect(find.text('הבוט ממשיך בלי לחכות לתשובה'), findsOneWidget);
      expect(find.text('תזכורת ראשונה'), findsNothing);
      final toggle = find.byType(AppSwitch).last;
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await settleSettings(tester);
      expect(repo.calls.last, 'updateCustomerBot {parkUnknownQuestions: true}');
      expect(find.text('תזכורת ראשונה'), findsOneWidget);
      expect(find.text('תזכורת שנייה'), findsOneWidget);
    });

    testWidgets('a step row opens its own page', (tester) async {
      final h = await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: SettingsPaths.customerBot,
      );
      await openRow(tester, '3. שריון המועד');
      expect(h.location, SettingsPaths.botStep(3));
      expect(find.text('שלב 3 מתוך 7'), findsOneWidget);
    });

    testWidgets(
      'the settings list links to the page and says how free the bot is',
      (tester) async {
        final h = await pumpSettings(tester, FakeSettingsRepository());
        await tester.scrollUntilVisible(
          find.text('בוט לקוחות'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('בפיקוח'), findsOneWidget);
        await tester.tap(find.text('בוט לקוחות'));
        await settleSettings(tester);
        expect(h.location, SettingsPaths.customerBot);
      },
    );
  });

  group('the steps', () {
    for (var n = 1; n <= 7; n++) {
      testWidgets('step $n opens with its settings, messages and preview', (
        tester,
      ) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(),
          at: SettingsPaths.botStep(n),
        );
        expect(find.text('שלב $n מתוך 7'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('כך זה נראה ללקוח'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('כך זה נראה ללקוח'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a step that does not exist goes back to the hub', (
      tester,
    ) async {
      final h = await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: '${SettingsPaths.customerBot}/step/9',
      );
      expect(h.location, SettingsPaths.customerBot);
    });

    testWidgets('payment instructions are saved from their sheet', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botDeposit);
      await openRow(tester, 'איך משלמים');
      await tester.enterText(sheetInput, 'ביט ל-050-1234567');
      await saveSheet(tester);
      expect(repo.calls.last, contains('payment=ביט ל-050-1234567'));
      expect(repo.policyData.paymentInstructions, 'ביט ל-050-1234567');
    });

    testWidgets('a consultation has a deposit here; a tattoo gets its own in the estimate', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botDeposit);
      expect(find.text('לפי ההערכה של כל עבודה'), findsOneWidget);
      expect(find.text('טאץ׳-אפ'), findsNothing);
      await openRow(tester, 'פגישת ייעוץ');
      await tester.enterText(sheetInput, '150');
      await saveSheet(tester);
      expect(repo.calls.last, 'updateCustomerBot {depositConsultation: 150}');
      await openRow(tester, 'פגישת ייעוץ');
      await tester.enterText(sheetInput, '');
      await saveSheet(tester);
      expect(repo.calls.last, 'updateCustomerBot {depositConsultation: null}');
      expect(repo.customerBotData.depositConsultation, isNull);
    });

    testWidgets('a deposit that is not a number is refused in the sheet', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botDeposit);
      await openRow(tester, 'פגישת ייעוץ');
      await tester.enterText(sheetInput, '0');
      await saveSheet(tester);
      expect(
        find.text('נא להזין סכום בין 1 ל-100,000, או להשאיר ריק'),
        findsOneWidget,
      );
      expect(
        repo.calls.where((c) => c.startsWith('updateCustomerBot')),
        isEmpty,
      );
    });
  });

  group('the messages', () {
    testWidgets('a text of the confirmation may be emptied, and the list says it is not sent', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botMessages, size: const Size(1440, 1400));
      expect(find.text('מגיעים לרחוב הדקל, יש חניה.'), findsOneWidget);
      await tester.tap(find.text('איך מגיעים'));
      await settleSettings(tester);
      expect(find.text('הוספה במקום הסמן'), findsNothing, reason: 'nothing to fill in');
      await tester.enterText(sheetInput, '');
      await tester.pump();
      expect(find.text('בלי טקסט, ההודעה הזאת לא נשלחת'), findsOneWidget);
      await saveSheet(tester);
      expect(repo.calls.last, 'updateCustomerBot {botTexts: {arrivalInfo: }}');
      expect(find.text('לא נשלחת'), findsOneWidget);
    });

    testWidgets('on a computer the steps are in pages that fit the window, under the switch between the two kinds', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botMessages, size: const Size(1440, 700));
      expectPageFits(tester);
      final kinds = find.byType(AppSegmentedControl);
      // The steps of the open page (the settings list beside the page has groups of its own).
      final steps = find.descendant(of: find.byType(PagedList), matching: find.textContaining(RegExp(r'^\d\. '))).hitTestable();
      final rows = find.descendant(of: find.byType(PagedList), matching: find.byType(BotTextLine)).hitTestable();
      List<String> shown() => [for (final e in steps.evaluate()) (e.widget as Text).data!];
      expect(kinds.hitTestable(), findsOneWidget);
      // Every step is whole on its page: none is cut by the pager.
      final pager = tester.getRect(find.byType(AppPager));
      final first = shown();
      expect(first, isNotEmpty);
      for (final e in rows.evaluate()) {
        expect(tester.getRect(find.byWidget(e.widget)).bottom, lessThanOrEqualTo(pager.top + 0.5));
      }

      await nextPage(tester);
      await settleSettings(tester);
      expectPageFits(tester);
      final second = shown();
      expect(second.toSet().intersection(first.toSet()), isEmpty, reason: 'no step is on two pages');
      expect(kinds.hitTestable(), findsOneWidget, reason: 'the switch stays over every page');
      expect(tester.takeException(), isNull);
    });

    testWidgets('on a computer the templates staff send are the last group of the pages', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botMessages, size: const Size(1440, 400));
      await tester.tap(find.textContaining('תבניות · '), warnIfMissed: false);
      await settleSettings(tester);
      expectPageFits(tester);
      final staff = find.descendant(of: find.byType(PagedList), matching: find.text('תבניות של הצוות')).hitTestable();
      for (var i = 0; i < 5 && staff.evaluate().isEmpty; i++) {
        await nextPage(tester);
        await settleSettings(tester);
      }
      expect(staff, findsOneWidget);
    });

    testWidgets('a phone keeps one scrolling list of steps', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botMessages);
      expect(find.byType(PagedList), findsNothing);
      expect(find.byType(AppPager), findsNothing);
    });

    testWidgets(
      'a placeholder the text does not take is refused, and only the edited text is sent',
      (tester) async {
        final repo = FakeSettingsRepository();
        await pumpSettings(tester, repo, at: SettingsPaths.botMessages);
        await openRow(tester, 'השריון פג');
        await tester.enterText(sheetInput, 'שוחרר {name}');
        await saveSheet(tester);
        expect(
          find.textContaining('המשתנה {name} לא קיים בהודעה הזאת'),
          findsOneWidget,
        );
        expect(
          repo.calls.where((c) => c.startsWith('updateCustomerBot')),
          isEmpty,
        );

        await tester.enterText(sheetInput, 'המועד ביום {weekday} שוחרר');
        await saveSheet(tester);
        expect(
          repo.calls.last,
          'updateCustomerBot {botTexts: {holdExpired: המועד ביום {weekday} שוחרר}}',
        );
      },
    );

    testWidgets('the templates tab lists them with whether Meta approved', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: SettingsPaths.botMessages,
      );
      await tester.tap(find.textContaining('תבניות · '));
      await settleSettings(tester);
      expect(find.byType(StatusBadge), findsWidgets);
      // The names come from the server's catalog, one per template, approved or not.
      expect(find.text('תזכורת לשריון'), findsOneWidget);
      expect(find.text('תזכורת אחרי שקט'), findsOneWidget);
      expect(find.text('לא אושרה'), findsOneWidget);
    });
  });
}
