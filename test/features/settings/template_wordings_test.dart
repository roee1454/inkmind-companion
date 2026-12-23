import 'dart:async';

import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/data/template_wording_models.dart';
import 'package:companion/features/settings/logic/wording_rules.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/team/widgets/team_sheet.dart';
import 'package:companion/ui/ui.dart' show AppButton, AppChip, AppDialogContent, MessageBubble, StatusBadge;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_support.dart';
import 'wordings_support.dart';

const _variables = [nameVariable, dayVariable, timeVariable];

final _sheet = find.byType(TeamSheetFrame);
final _sheetInput = find.descendant(of: _sheet, matching: find.byType(EditableText));

Finder _inSheet(Finder f) => find.descendant(of: _sheet, matching: f);

AppButton _button(WidgetTester tester, String label) => tester.widget<AppButton>(find.widgetWithText(AppButton, label));

/// Scrolls the page until [target] is built and in view (the page builds its lower parts only when they are reached).
Future<void> _show(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(target, 200, scrollable: find.byType(Scrollable).first);
  await tester.ensureVisible(target);
  await tester.pump();
}

/// Scrolls the page to [target] and taps it.
Future<void> _tap(WidgetTester tester, Finder target) async {
  await _show(tester, target);
  await tester.tap(target);
  await settleSettings(tester);
}

Future<SettingsHarness> _open(
  WidgetTester tester,
  FakeTemplateWordings wordings, {
  String key = 'hold_reminder',
  StaffRole role = StaffRole.owner,
  bool settle = true,
}) => pumpSettings(
  tester,
  FakeSettingsRepository(),
  at: SettingsPaths.botTemplate(key),
  role: role,
  wordings: wordings,
  settle: settle,
);

void main() {
  group('the rules Meta checks by machine', () {
    test('a wording that keeps them may be sent', () {
      expect(wordingProblem('היי {name}, המועד שלך ביום {day} בשעה {time} עדיין שמור לך.', _variables), isNull);
      expect(wordingProblem('המועד שלך שמור, אפשר לענות כאן.', _variables), isNull);
    });

    test('each broken rule is named in words staff can act on', () {
      String? problem(String body) => wordingProblem(body, _variables);
      expect(problem('  \n '), 'הנוסח ריק.');
      expect(problem('היי {{1}}, מה שלומך היום'), contains('סוגריים מסולסלים בודדים'));
      expect(problem('היי {name, מה שלומך היום'), contains('סוגר מסולסל בלי משתנה'));
      expect(problem('היי {artist}, מה שלומך היום'), 'המשתנה {artist} לא קיים בתבנית הזאת.');
      expect(problem('{name} שלום, המועד שלך שמור'), contains('שמתחיל במשתנה'));
      expect(problem('✨ {name} שלום, המועד שלך שמור'), contains('שמתחיל במשתנה'));
      expect(problem('שלום, המועד שלך שמור {name}'), contains('שמסתיים במשתנה'));
      expect(problem('שלום, המועד שלך שמור {name} 🖤'), contains('שמסתיים במשתנה'));
      expect(problem('היי {name} {day} המועד שלך שמור לך'), 'בין שני משתנים צריכה להיות לפחות מילה אחת.');
      expect(problem('היי {name} ביום {day} שמור'), contains('לפחות 5 מילים'));
      expect(problem('היי {name}, ${'מילה ' * 300}'), 'הנוסח ארוך מדי: עד 1024 תווים.');
    });

    test('the text is tidied the way Meta stores it', () {
      expect(tidyWording('  היי   {name}\t,\r\n\n\n\nמה  נשמע \n'), 'היי {name} ,\n\nמה נשמע');
    });

    test('a sales word is a hint, and a word inside another is not one', () {
      expect(salesWordIn('מחכה לך הנחה קטנה'), 'הנחה');
      expect(salesWordIn('A free consultation'), 'free');
      expect(salesWordIn('Move freely after the session'), isNull);
      expect(salesWordIn('המועד שלך שמור'), isNull);
    });

    test('variables are filled, and an unknown one stays as written', () {
      expect(fillWording('היי {name}, ביום {day}', {'name': 'דנה'}), 'היי דנה, ביום {day}');
    });

    test('a row shows a message as one line', () {
      expect(wordingLine('היי דנה ✨\nהמועד שלך שמור.\n\nאפשר לענות כאן'), 'היי דנה ✨ המועד שלך שמור. אפשר לענות כאן');
    });
  });

  group('what a language of a template shows', () {
    test('the wording in use is what customers get, and a new one starts from it', () {
      final l = holdTemplate(wordings: [wordingOf(id: 'mine', body: 'הנוסח שלי {name} כאן', inUse: true)]).of(WordingLanguage.he);
      expect(l.sentBody, 'הנוסח שלי {name} כאן');
      expect(l.draft, 'הנוסח שלי {name} כאן');
      expect(l.others, isEmpty);
    });

    test('without an approved text nothing is sent', () {
      final l = holdTemplate(originalApproved: false).of(WordingLanguage.he);
      expect(l.sentBody, isNull);
      expect(l.draft, holdOriginal);
    });

    test('only the newest wording counts as turned down; older ones are kept below', () {
      final l = holdTemplate(
        wordings: [
          wordingOf(id: 'new', state: WordingState.marketing),
          wordingOf(id: 'old', state: WordingState.rejected, reason: 'התוכן נראה שיווקי'),
          wordingOf(id: 'ok'),
        ],
      ).of(WordingLanguage.he);
      expect(l.turnedDown?.id, 'new');
      expect([for (final w in l.others) w.id], ['old', 'ok']);
      expect(l.sentBody, holdOriginal);
    });
  });

  group('the template page', () {
    testWidgets('shows the original customers get and offers a new wording', (tester) async {
      await _open(tester, FakeTemplateWordings());
      expect(find.text('תזכורת לשריון'), findsOneWidget);
      expect(find.text('מה הלקוח מקבל עכשיו'), findsOneWidget);
      expect(tester.widget<MessageBubble>(find.byType(MessageBubble)).senderLabel, 'הנוסח המקורי');
      expect(find.widgetWithText(AppButton, 'כתיבת נוסח חדש'), findsOneWidget);
      expect(find.text('נוסחים נוספים'), findsNothing);
    });

    testWidgets('a new wording is sent to Meta and then waits, while the original stays in use', (tester) async {
      final wordings = FakeTemplateWordings();
      await _open(tester, wordings);
      await _tap(tester, find.widgetWithText(AppButton, 'כתיבת נוסח חדש'));

      // The editor opens on the wording in use, so nothing can be sent until it changes, and it says so.
      expect(tester.widget<EditableText>(_sheetInput).controller.text, holdOriginal);
      expect(_button(tester, 'שליחה לאישור של מטא').onPressed, isNull);
      expect(_inSheet(find.text('אחרי שינוי בנוסח אפשר לשלוח אותו לאישור.')), findsOneWidget);

      await tester.enterText(_sheetInput, '  היי {name},   שמרתי לך את יום {day} בשעה {time}, מחכה לתשובה. ');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, 'שליחה לאישור של מטא'));
      await settleSettings(tester);

      expect(wordings.calls, contains('submit hold_reminder he היי {name}, שמרתי לך את יום {day} בשעה {time}, מחכה לתשובה.'));
      expect(_sheet, findsNothing);
      expect(find.text('נוסח חדש, ממתין לאישור של מטא'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'כתיבת נוסח חדש'), findsNothing);
      final labels = [for (final b in tester.widgetList<MessageBubble>(find.byType(MessageBubble))) b.senderLabel];
      expect(labels, ['הנוסח המקורי', 'ממתין לאישור']);
    });

    testWidgets('the editor names the broken rule as it is typed and adds a variable at the cursor', (tester) async {
      final wordings = FakeTemplateWordings();
      await _open(tester, wordings);
      await _tap(tester, find.widgetWithText(AppButton, 'כתיבת נוסח חדש'));

      await tester.enterText(_sheetInput, 'המועד שלך עדיין שמור לך אצלי ');
      await tester.pump();
      expect(_button(tester, 'שליחה לאישור של מטא').onPressed, isNotNull);

      await tester.tap(_inSheet(find.widgetWithText(AppChip, 'שם הלקוח/ה')));
      await tester.pump();
      expect(tester.widget<EditableText>(_sheetInput).controller.text, 'המועד שלך עדיין שמור לך אצלי {name}');
      expect(find.textContaining('שמסתיים במשתנה'), findsOneWidget);
      expect(_button(tester, 'שליחה לאישור של מטא').onPressed, isNull);
      expect(wordings.calls.where((c) => c.startsWith('submit')), isEmpty);
    });

    testWidgets('a word that reads as marketing is flagged before sending', (tester) async {
      await _open(tester, FakeTemplateWordings());
      await _tap(tester, find.widgetWithText(AppButton, 'כתיבת נוסח חדש'));
      await tester.enterText(_sheetInput, 'היי {name}, מחכה לך הנחה על הקעקוע הבא');
      await tester.pump();
      expect(_inSheet(find.textContaining('המילה "הנחה" נשמעת למטא כמו שיווק')), findsOneWidget);
    });

    testWidgets("the server's refusal stays in the editor with the text kept", (tester) async {
      final wordings = FakeTemplateWordings(
        errors: {'submit': const AppError(code: 'template_submit_failed', message: 'מטא לא קיבלה את הנוסח: יש כבר תבנית בשם הזה', status: 502)},
      );
      await _open(tester, wordings);
      await _tap(tester, find.widgetWithText(AppButton, 'כתיבת נוסח חדש'));
      await tester.enterText(_sheetInput, 'היי {name}, המועד שלך שמור אצלי עד מחר');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, 'שליחה לאישור של מטא'));
      await settleSettings(tester);

      expect(_sheet, findsOneWidget);
      expect(find.text('מטא לא קיבלה את הנוסח: יש כבר תבנית בשם הזה'), findsOneWidget);
      expect(tester.widget<EditableText>(_sheetInput).controller.text, 'היי {name}, המועד שלך שמור אצלי עד מחר');

      // The next keystroke clears it.
      await tester.enterText(_sheetInput, 'היי {name}, המועד שלך שמור אצלי עד מחר בערב');
      await tester.pump();
      expect(find.text('מטא לא קיבלה את הנוסח: יש כבר תבנית בשם הזה'), findsNothing);
    });

    testWidgets('while the wording is on its way the editor cannot be sent twice', (tester) async {
      final gate = Completer<void>();
      final wordings = FakeTemplateWordings(gates: {'submit': gate});
      await _open(tester, wordings);
      await _tap(tester, find.widgetWithText(AppButton, 'כתיבת נוסח חדש'));
      await tester.enterText(_sheetInput, 'היי {name}, המועד שלך שמור אצלי עד מחר');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, 'שליחה לאישור של מטא'));
      await tester.pump();
      expect(find.widgetWithText(AppButton, 'שולח למטא…'), findsOneWidget);
      expect(_button(tester, 'שולח למטא…').loading, isTrue);
      gate.complete();
      await settleSettings(tester);
      expect(_sheet, findsNothing);
      expect(wordings.calls.where((c) => c.startsWith('submit')).length, 1);
    });

    testWidgets('a waiting wording can be withdrawn after a confirmation', (tester) async {
      final wordings = FakeTemplateWordings(
        templates: [holdTemplate(wordings: [wordingOf(id: 'w9', state: WordingState.waiting)])],
      );
      await _open(tester, wordings);
      expect(find.textContaining('נשלח למטא ב-20 בדצמבר 2026 · רועי'), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, 'ביטול הבקשה'));
      expect(find.text('לבטל את הבקשה?'), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(AppDialogContent), matching: find.widgetWithText(AppButton, 'ביטול הבקשה')));
      await settleSettings(tester);
      expect(wordings.calls, contains('withdraw w9'));
      expect(find.text('נוסח חדש, ממתין לאישור של מטא'), findsNothing);
      expect(find.widgetWithText(AppButton, 'כתיבת נוסח חדש'), findsOneWidget);
    });

    testWidgets("a refused wording shows Meta's reason and is rewritten from its own text", (tester) async {
      final wordings = FakeTemplateWordings(
        templates: [
          holdTemplate(
            wordings: [wordingOf(id: 'bad', body: 'היי {name}, נוסח שנדחה אצל מטא אתמול', state: WordingState.rejected, reason: 'התוכן נראה שיווקי')],
          ),
        ],
      );
      await _open(tester, wordings);
      expect(find.text('הנוסח החדש לא נכנס לשימוש'), findsOneWidget);
      expect(find.textContaining('מטא לא אישרה את הנוסח: התוכן נראה שיווקי.'), findsOneWidget);
      expect(find.textContaining('הלקוחות ממשיכים לקבל את הנוסח שלמעלה'), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, 'ניסוח מחדש'));
      expect(tester.widget<EditableText>(_sheetInput).controller.text, 'היי {name}, נוסח שנדחה אצל מטא אתמול');
    });

    testWidgets('a wording Meta filed as marketing says why it is not sent, and can be deleted', (tester) async {
      final wordings = FakeTemplateWordings(
        templates: [holdTemplate(wordings: [wordingOf(id: 'mk', state: WordingState.marketing)])],
      );
      await _open(tester, wordings);
      expect(find.textContaining('מטא סיווגה את הנוסח כשיווקי, ולכן הוא לא נשלח.'), findsOneWidget);
      await _tap(tester, find.widgetWithText(AppButton, 'מחיקה'));
      expect(find.text('למחוק את הנוסח?'), findsOneWidget);
      await tester.tap(find.descendant(of: find.byType(AppDialogContent), matching: find.widgetWithText(AppButton, 'מחיקה')));
      await settleSettings(tester);
      expect(wordings.calls, contains('withdraw mk'));
      expect(find.text('הנוסח החדש לא נכנס לשימוש'), findsNothing);
    });

    testWidgets('with a wording in use, the original is one tap away', (tester) async {
      final wordings = FakeTemplateWordings(
        templates: [holdTemplate(wordings: [wordingOf(id: 'mine', inUse: true)])],
      );
      await _open(tester, wordings);
      expect(tester.widget<MessageBubble>(find.byType(MessageBubble).first).senderLabel, 'הנוסח שלכם');
      expect(find.textContaining('נוסח שנכתב כאן ואושר במטא ב-20'), findsOneWidget);

      await _tap(tester, find.text('הנוסח המקורי'));
      await tester.tap(_inSheet(find.widgetWithText(AppButton, 'חזרה לנוסח המקורי')));
      await settleSettings(tester);
      expect(wordings.calls, contains('use hold_reminder he null'));
      expect(tester.widget<MessageBubble>(find.byType(MessageBubble).first).senderLabel, 'הנוסח המקורי');
    });

    testWidgets('an approved wording that is not in use can be put back in use', (tester) async {
      final wordings = FakeTemplateWordings(
        templates: [holdTemplate(wordings: [wordingOf(id: 'spare')])],
      );
      await _open(tester, wordings);
      expect(find.text('נוסחים נוספים'), findsOneWidget);
      await _tap(tester, find.text('נוסח מאושר'));
      await tester.tap(_inSheet(find.widgetWithText(AppButton, 'שימוש בנוסח הזה')));
      await settleSettings(tester);
      expect(wordings.calls, contains('use hold_reminder he spare'));
      expect(tester.widget<MessageBubble>(find.byType(MessageBubble).first).senderLabel, 'הנוסח שלכם');
    });

    testWidgets('a change the server refuses says so and leaves the page as it was', (tester) async {
      final wordings = FakeTemplateWordings(
        templates: [holdTemplate(wordings: [wordingOf(id: 'spare')])],
        errors: {'use': const AppError(code: 'template_wording_not_approved', message: 'אפשר להשתמש רק בנוסח שמטא אישרה כהודעת שירות.', status: 409)},
      );
      await _open(tester, wordings);
      await _tap(tester, find.text('נוסח מאושר'));
      await tester.tap(_inSheet(find.widgetWithText(AppButton, 'שימוש בנוסח הזה')));
      await settleSettings(tester);
      expect(find.text('אפשר להשתמש רק בנוסח שמטא אישרה כהודעת שירות.'), findsOneWidget);
      expect(tester.widget<MessageBubble>(find.byType(MessageBubble).first).senderLabel, 'הנוסח המקורי');
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('an artist reads the page and cannot send, use or delete', (tester) async {
      final wordings = FakeTemplateWordings(
        templates: [
          holdTemplate(wordings: [wordingOf(id: 'wait', state: WordingState.waiting), wordingOf(id: 'spare')]),
        ],
      );
      await _open(tester, wordings, role: StaffRole.staff);
      expect(find.widgetWithText(AppButton, 'ביטול הבקשה'), findsNothing);
      await _show(tester, find.text('רק בעלים ומנהלים יכולים לשלוח נוסח חדש לאישור.'));
      expect(find.widgetWithText(AppButton, 'כתיבת נוסח חדש'), findsNothing);
      await _tap(tester, find.text('נוסח מאושר'));
      expect(_inSheet(find.widgetWithText(AppButton, 'סגירה')), findsOneWidget);
      expect(_inSheet(find.widgetWithText(AppButton, 'שימוש בנוסח הזה')), findsNothing);
      expect(_inSheet(find.widgetWithText(AppButton, 'מחיקת הנוסח')), findsNothing);
    });

    testWidgets('a server that cannot reach the business account says why nothing can be sent', (tester) async {
      await _open(tester, FakeTemplateWordings(canSubmit: false));
      expect(find.textContaining('אי אפשר לשלוח מכאן נוסח חדש'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'כתיבת נוסח חדש'), findsNothing);
    });

    testWidgets('a template with nothing approved says what customers miss, and its first wording can be written', (tester) async {
      final wordings = FakeTemplateWordings();
      await _open(tester, wordings, key: 'booking_nudge');
      expect(find.byType(MessageBubble), findsNothing);
      expect(find.textContaining('לתבנית אין נוסח מאושר במטא. עד שיהיה, הבוט לא יכול לשלוח אותה'), findsOneWidget);

      await _tap(tester, find.widgetWithText(AppButton, 'כתיבת נוסח'));
      // Nothing to start from: the field is empty, and there is no preview of an empty message.
      expect(tester.widget<EditableText>(_sheetInput).controller.text, isEmpty);
      expect(_inSheet(find.text('כתבו את ההודעה כמו שהלקוח יקבל אותה.')), findsOneWidget);
      expect(_inSheet(find.byType(MessageBubble)), findsNothing);
      expect(_inSheet(find.textContaining('אחרי האישור התבנית נשלחת בנוסח הזה.')), findsOneWidget);
      await tester.enterText(_sheetInput, 'היי {name}, רציתי לבדוק אם עדיין מתאים לך לקבוע');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, 'שליחה לאישור של מטא'));
      await settleSettings(tester);
      expect(wordings.calls, contains('submit booking_nudge he היי {name}, רציתי לבדוק אם עדיין מתאים לך לקבוע'));
    });

    testWidgets('a template of the staff with nothing approved says it cannot be sent from a chat', (tester) async {
      await _open(tester, FakeTemplateWordings(), key: 'general_update');
      await tester.tap(find.text('English'), warnIfMissed: false);
      await settleSettings(tester);
      expect(find.text('לתבנית אין נוסח מאושר במטא באנגלית, ולכן אי אפשר לשלוח אותה מהשיחה.'), findsOneWidget);
    });

    testWidgets('English has its own original, and its editor is written left to right', (tester) async {
      final wordings = FakeTemplateWordings();
      await _open(tester, wordings);
      await tester.tap(find.text('English'), warnIfMissed: false);
      await settleSettings(tester);
      expect(tester.widget<MessageBubble>(find.byType(MessageBubble)).text, contains('your slot on'));

      await _tap(tester, find.widgetWithText(AppButton, 'כתיבת נוסח חדש'));
      expect(_inSheet(find.text('נוסח חדש באנגלית')), findsOneWidget);
      expect(tester.widget<EditableText>(_sheetInput).textDirection, TextDirection.ltr);
      await tester.enterText(_sheetInput, 'Hi {name}, your slot on {day} at {time} is waiting for you.');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, 'שליחה לאישור של מטא'));
      await settleSettings(tester);
      expect(wordings.calls, contains('submit hold_reminder en Hi {name}, your slot on {day} at {time} is waiting for you.'));
      // The Hebrew side is untouched.
      await tester.tap(find.text('עברית'), warnIfMissed: false);
      await settleSettings(tester);
      expect(find.text('נוסח חדש, ממתין לאישור של מטא'), findsNothing);
    });

    testWidgets('when Meta cannot be read the page says so and tries again', (tester) async {
      final wordings = FakeTemplateWordings(errors: {'list': const AppError(code: 'whatsapp_connection_failed', message: 'x', status: 502)});
      await _open(tester, wordings);
      expect(find.text('לא הצלחנו לקרוא את התבניות ממטא'), findsOneWidget);
      wordings.errors = const {};
      await tester.tap(find.widgetWithText(AppButton, 'ניסיון חוזר'));
      await settleSettings(tester);
      expect(find.text('מה הלקוח מקבל עכשיו'), findsOneWidget);
    });

    testWidgets('a template that does not exist leads back to the list', (tester) async {
      final h = await _open(tester, FakeTemplateWordings(), key: 'no_such_template');
      expect(find.text('התבנית לא נמצאה'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'לכל התבניות'));
      await settleSettings(tester);
      // Opened by its address there is no list behind it, so back lands on the bot's pages.
      expect(h.location, SettingsPaths.customerBot);
      expect(find.text('התבנית לא נמצאה'), findsNothing);
    });
  });

  group('the templates tab', () {
    Future<SettingsHarness> openTab(WidgetTester tester, FakeTemplateWordings wordings) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botMessages, wordings: wordings);
      await tester.tap(find.textContaining('תבניות · '), warnIfMissed: false);
      await settleSettings(tester);
      return h;
    }

    testWidgets('counts every template and marks where a new wording stands', (tester) async {
      await openTab(
        tester,
        FakeTemplateWordings(
          templates: [
            nudgeTemplate,
            holdTemplate(wordings: [wordingOf(state: WordingState.waiting)]),
            updateTemplate,
          ],
        ),
      );
      expect(find.text('תבניות · 3'), findsOneWidget);
      expect(find.widgetWithText(StatusBadge, 'ממתין למטא'), findsOneWidget);
      expect(find.widgetWithText(StatusBadge, 'לא אושרה'), findsOneWidget);
      // A template outside the journey has its own group.
      expect(find.text('תבניות של הצוות'), findsOneWidget);
      expect(find.text('עדכון כללי'), findsOneWidget);
    });

    testWidgets('a refused wording is marked on its row', (tester) async {
      await openTab(
        tester,
        FakeTemplateWordings(templates: [holdTemplate(wordings: [wordingOf(state: WordingState.rejected)])]),
      );
      expect(find.widgetWithText(StatusBadge, 'נוסח נדחה'), findsOneWidget);
    });

    testWidgets('so is one Meta filed as marketing, in its own words', (tester) async {
      await openTab(
        tester,
        FakeTemplateWordings(templates: [holdTemplate(wordings: [wordingOf(state: WordingState.marketing)])]),
      );
      expect(find.widgetWithText(StatusBadge, 'סווג כשיווקי'), findsOneWidget);
    });

    testWidgets('the row shows the wording in use and opens the template page', (tester) async {
      final h = await openTab(
        tester,
        FakeTemplateWordings(
          templates: [holdTemplate(wordings: [wordingOf(body: 'היי {name}, הנוסח של הסטודיו ליום {day} בשעה {time} כאן', inUse: true)])],
        ),
      );
      expect(find.textContaining('הנוסח של הסטודיו'), findsOneWidget);
      expect(find.widgetWithText(StatusBadge, 'הנוסח שלכם'), findsOneWidget);
      await _tap(tester, find.text('תזכורת לשריון'));
      expect(h.location, SettingsPaths.botTemplate('hold_reminder'));
      expect(find.text('מה הלקוח מקבל עכשיו'), findsOneWidget);
    });
  });
}
