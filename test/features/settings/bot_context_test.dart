import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/data/customer_bot_models.dart';
import 'package:companion/features/settings/logic/customer_bot_format.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/ui/ui.dart' show AppButton, AppTextArea;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'settings_support.dart';

const _written = 'הסטודיו בקומה השנייה, בלי מעלית.\nחניה בכחול־לבן ברחוב.';

/// A studio that already wrote its context, with nothing recorded yet.
Future<FakeSettingsRepository> _studioWith(String text) async {
  final repo = FakeSettingsRepository();
  await repo.updateCustomerBot({'botContext': text});
  repo.calls.clear();
  return repo;
}

final _input = find.descendant(of: find.byType(AppTextArea), matching: find.byType(EditableText));

Iterable<String> _saves(FakeSettingsRepository repo) => repo.calls.where((c) => c.startsWith('updateCustomerBot'));

Future<void> _open(WidgetTester tester, String title) async {
  final row = find.text(title);
  await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
  await tester.ensureVisible(row);
  await tester.pump();
  await tester.tap(row);
  await settleSettings(tester);
}

void main() {
  group('the helpers', () {
    test('the row shows where the text starts, or that nothing was written', () {
      expect(botContextSummary(''), 'עוד לא נכתב');
      expect(botContextSummary('\n  \nקומה שנייה\nחניה ברחוב'), 'קומה שנייה');
    });

    test('a text is too long only past the limit, counted as the field counts it', () {
      expect(botContextTooLong('א' * botContextMax), isNull);
      expect(botContextTooLong('${'א' * botContextMax}\n'), 'ארוך מדי בתו אחד. קצרו את הטקסט כדי לשמור.');
      expect(botContextTooLong('א' * (botContextMax + 1)), 'ארוך מדי בתו אחד. קצרו את הטקסט כדי לשמור.');
      expect(botContextTooLong('א' * (botContextMax + 12)), 'ארוך מדי ב-12 תווים. קצרו את הטקסט כדי לשמור.');
    });
  });

  group('on the bot page', () {
    testWidgets('what the bot knows is one group: the studio context and the FAQ', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.customerBot);
      expect(find.text('מה הבוט יודע'), findsOneWidget);
      expect(find.text('מידע על הסטודיו'), findsOneWidget);
      expect(find.text('עוד לא נכתב'), findsOneWidget);
      expect(find.text('שאלות נפוצות'), findsOneWidget);
      expect(find.text('שאלה אחת'), findsOneWidget);
    });

    testWidgets('the context row starts with what was written and opens its page', (tester) async {
      final h = await pumpSettings(tester, await _studioWith(_written), at: SettingsPaths.customerBot);
      expect(find.text('הסטודיו בקומה השנייה, בלי מעלית.'), findsOneWidget);
      await _open(tester, 'מידע על הסטודיו');
      expect(h.location, SettingsPaths.botContext);
    });

    testWidgets('the FAQ row opens the FAQ', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.customerBot);
      await _open(tester, 'שאלות נפוצות');
      expect(h.location, SettingsPaths.botFaq);
    });

    testWidgets('step 1 no longer holds the FAQ', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botStep(1));
      expect(find.text('כשהלקוח משתתק'), findsOneWidget);
      expect(find.text('שאלות נפוצות · 1'), findsNothing);
      expect(find.text('ניהול השאלות'), findsNothing);
    });
  });

  group('the page', () {
    testWidgets('starts empty, with what is worth writing and no save bar', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botContext);
      expect(find.text('מידע על הסטודיו'), findsWidgets);
      expect(tester.widget<EditableText>(_input).controller.text, isEmpty);
      expect(find.text('0/$botContextMax'), findsOneWidget);
      expect(find.text('מה כדאי לכתוב'), findsOneWidget);
      expect(find.textContaining('זה מידע, לא הוראות.'), findsOneWidget);
      expect(button('שמירה'), findsNothing);
    });

    testWidgets('shows what the studio wrote', (tester) async {
      await pumpSettings(tester, await _studioWith(_written), at: SettingsPaths.botContext);
      expect(tester.widget<EditableText>(_input).controller.text, _written);
      expect(button('שמירה'), findsNothing);
    });

    testWidgets('a change is saved trimmed, as the one field, and the bar goes away', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botContext);
      await tester.enterText(_input, '  מקעקעים מגיל 18 בלבד.\n');
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(_saves(repo), ['updateCustomerBot {botContext: מקעקעים מגיל 18 בלבד.}']);
      expect(repo.customerBotData.studioContext, 'מקעקעים מגיל 18 בלבד.');
      expect(find.text('המידע נשמר'), findsOneWidget);
      expect(button('שמירה'), findsNothing);
    });

    testWidgets('only spaces added is not a change', (tester) async {
      await pumpSettings(tester, await _studioWith(_written), at: SettingsPaths.botContext);
      await tester.enterText(_input, '$_written  \n');
      await settleSettings(tester);
      expect(button('שמירה'), findsNothing);
    });

    testWidgets('clearing the text is a change that saves an empty text', (tester) async {
      final repo = await _studioWith(_written);
      await pumpSettings(tester, repo, at: SettingsPaths.botContext);
      await tester.enterText(_input, '');
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(_saves(repo), ['updateCustomerBot {botContext: }']);
    });

    testWidgets('a text past the limit says by how much and cannot be saved until it is cut', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botContext);
      await tester.enterText(_input, 'א' * (botContextMax + 37));
      await settleSettings(tester);
      expect(find.text('ארוך מדי ב-37 תווים. קצרו את הטקסט כדי לשמור.'), findsOneWidget);
      expect(find.text('${botContextMax + 37}/$botContextMax'), findsOneWidget);
      expect(tester.widget<AppButton>(button('שמירה')).onPressed, isNull);
      await tester.tap(button('שמירה'), warnIfMissed: false);
      await settleSettings(tester);
      expect(_saves(repo), isEmpty);

      await tester.enterText(_input, 'א' * botContextMax);
      await settleSettings(tester);
      expect(find.textContaining('ארוך מדי'), findsNothing);
      expect(tester.widget<AppButton>(button('שמירה')).onPressed, isNotNull);
    });

    testWidgets('what the server refuses is shown, and the text stays to try again', (tester) async {
      final repo = FakeSettingsRepository(errors: {'updateCustomerBot': AppError.network});
      await pumpSettings(tester, repo, at: SettingsPaths.botContext);
      await tester.enterText(_input, 'חניה ברחוב.');
      await tester.pump();
      await tapSave(tester);
      await settleSettings(tester);
      expect(find.text(AppError.network.message), findsOneWidget);
      expect(find.text('המידע נשמר'), findsNothing);
      expect(tester.widget<EditableText>(_input).controller.text, 'חניה ברחוב.');
      expect(tester.widget<AppButton>(button('שמירה')).onPressed, isNotNull);
    });

    testWidgets('the fixed answers are one step away', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botContext);
      expect(find.text('צריך תשובה מילה במילה?'), findsOneWidget);
      await _open(tester, 'שאלות נפוצות');
      expect(h.location, SettingsPaths.botFaq);
    });

    testWidgets('the back arrow returns to the bot page', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botContext);
      await tester.tap(find.bySemanticsLabel('חזרה'));
      await settleSettings(tester);
      expect(h.location, SettingsPaths.customerBot);
    });
  });

  group('for a member who may not change settings', () {
    testWidgets('the text is there to read, with nothing to type in or save', (tester) async {
      final repo = await _studioWith(_written);
      await pumpSettings(tester, repo, at: SettingsPaths.botContext, role: StaffRole.staff);
      expect(find.text('רק בעלים ומנהלים יכולים לשנות את ההגדרות האלה.'), findsOneWidget);
      expect(find.text(_written), findsOneWidget);
      expect(find.byType(AppTextArea), findsNothing);
      expect(find.text('מה כדאי לכתוב'), findsNothing);
      expect(button('שמירה'), findsNothing);
      expect(find.text('שאלות נפוצות'), findsOneWidget);
    });

    testWidgets('an empty context says so', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botContext, role: StaffRole.staff);
      expect(find.textContaining('הסטודיו עוד לא כתב מידע לבוט'), findsOneWidget);
      expect(find.byType(AppTextArea), findsNothing);
    });
  });
}
