import 'package:companion/core/auth/session.dart';
import 'package:companion/features/settings/data/customer_bot_models.dart';
import 'package:companion/features/settings/logic/customer_bot_format.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/ui/ui.dart' show AppTextArea;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'settings_support.dart';

Future<void> typeText(WidgetTester tester, String label, String value) =>
    tester.enterText(
      find
          .descendant(
            of: find.widgetWithText(AppTextArea, label),
            matching: find.byType(EditableText),
          )
          .last,
      value,
    );

void main() {
  group('the helpers', () {
    test(
      'hour lists come out ascending, and an entry that is not a number fails',
      () {
        expect(parseHourList('24, 6'), [6, 24]);
        expect(parseHourList(''), isEmpty);
        expect(parseHourList('12, ab'), isNull);
      },
    );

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

  group('the page', () {
    testWidgets(
      'shows the saved settings and keeps save hidden until something changed',
      (tester) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(),
          at: SettingsPaths.customerBot,
        );
        expect(find.text('מי עונה ללקוחות'), findsOneWidget);
        expect(find.text('העוזר הישן'), findsOneWidget);
        expect(
          find.textContaining('ההגדרות שבדף הזה ייכנסו לתוקף רק כשתעברו'),
          findsOneWidget,
        );
        expect(button('שמירה'), findsNothing);
      },
    );

    testWidgets('an artist can read it but not change it', (tester) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: SettingsPaths.customerBot,
        role: StaffRole.staff,
      );
      expect(
        find.text('רק בעלים ומנהלים יכולים לשנות את ההגדרות האלה.'),
        findsOneWidget,
      );
      expect(button('שמירה'), findsNothing);
    });

    testWidgets('switching the engine asks first and sends only the engine', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.customerBot);
      await tester.tap(find.text('הבוט החדש'));
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(find.text('להעביר לבוט החדש?'), findsOneWidget);
      await tester.tap(button('להמשיך'));
      await settleSettings(tester);
      expect(repo.calls.last, 'updateCustomerBot {botEngine: machines}');
      expect(repo.customerBotData.engine, BotEngine.machines);
    });

    testWidgets(
      'a wait that is not in range is refused before anything is sent',
      (tester) async {
        final repo = FakeSettingsRepository();
        await pumpSettings(tester, repo, at: SettingsPaths.customerBot);
        await type(tester, 'כמה זמן מועד נשאר משוריין', '999');
        await tester.pump();
        await tapSave(tester);
        await settleSettings(tester);
        expect(find.text('נא להזין מספר בין 1 ל-336'), findsOneWidget);
        expect(
          repo.calls.where((c) => c.startsWith('updateCustomerBot')),
          isEmpty,
        );
      },
    );

    testWidgets('a nudge after the abandon is refused, as the server would', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.customerBot);
      await type(tester, 'תזכורת ללקוח שלא ענה', '200');
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(
        find.text('התזכורת ללקוח צריכה לצאת לפני שהבקשה ננטשת'),
        findsOneWidget,
      );
      expect(
        repo.calls.where((c) => c.startsWith('updateCustomerBot')),
        isEmpty,
      );
    });

    testWidgets(
      'a deposit is sent for the kind that changed, and an empty one clears it',
      (tester) async {
        final repo = FakeSettingsRepository();
        await pumpSettings(tester, repo, at: SettingsPaths.customerBot);
        await type(tester, 'קעקוע', '');
        await type(tester, 'פגישת ייעוץ', '150');
        await tester.pump();
        await tapSave(tester);
        await settleSettings(tester);
        expect(repo.customerBotData.depositSession, isNull);
        expect(repo.customerBotData.depositConsultation, 150);
        expect(repo.calls.last, contains('depositSession: null'));
      },
    );

    testWidgets('the studio cancellation text is editable and sent alone', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.customerBot);
      await typeText(
        tester,
        'הסטודיו ביטל את התור',
        'סליחה, התור ביום {weekday} בוטל',
      );
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(
        repo.calls.last,
        'updateCustomerBot {botTexts: {studioCancelled: סליחה, התור ביום {weekday} בוטל}}',
      );
    });

    testWidgets(
      'only the text that changed is sent, and a placeholder the text does not take is refused',
      (tester) async {
        final repo = FakeSettingsRepository();
        await pumpSettings(tester, repo, at: SettingsPaths.customerBot);
        await typeText(tester, 'השריון פג', 'שוחרר {name}');
        await tester.pump();
        await tapSave(tester);
        await settleSettings(tester);
        expect(
          find.textContaining('המשתנה {name} לא קיים בטקסט הזה'),
          findsOneWidget,
        );
        expect(
          repo.calls.where((c) => c.startsWith('updateCustomerBot')),
          isEmpty,
        );

        await typeText(tester, 'השריון פג', 'המועד ביום {weekday} שוחרר');
        await tester.pump();
        await tapSave(tester);
        await settleSettings(tester);
        expect(
          repo.calls.last,
          'updateCustomerBot {botTexts: {holdExpired: המועד ביום {weekday} שוחרר}}',
        );
      },
    );

    testWidgets(
      'the settings list links to the page and says whether the new bot is on',
      (tester) async {
        final repo = FakeSettingsRepository();
        final h = await pumpSettings(tester, repo);
        await tester.scrollUntilVisible(
          find.text('בוט לקוחות'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('לא פעיל'), findsOneWidget);
        await tester.tap(find.text('בוט לקוחות'));
        await settleSettings(tester);
        expect(h.location, SettingsPaths.customerBot);
      },
    );
  });
}
