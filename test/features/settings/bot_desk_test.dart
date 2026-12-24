import 'dart:async';

import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/data/customer_bot_models.dart';
import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/settings/widgets/bot_line_editor.dart';
import 'package:companion/features/settings/widgets/bot_step_desk.dart';
import 'package:companion/features/settings/widgets/settings_line.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart' show EditableText, Size;
import 'package:flutter_test/flutter_test.dart';

import 'settings_support.dart';

/// The customer bot on a computer: values change where they stand, and nothing written is lost when a save is refused.
const _wide = Size(1440, 900);
const _windows = [Size(1024, 700), Size(1100, 768), _wide, Size(1920, 1080)];

const _long = 'שם ארוך מאוד של סטודיו לקעקועים ברחוב בעל שם ארוך לא פחות, קומה ארבע עשרה, כניסה מהחצר האחורית';

Finder _line(String title) => find.ancestor(of: find.text(title), matching: find.byType(SettingsLine)).first;
Finder _in(String title, Type what) => find.descendant(of: _line(title), matching: find.byType(what));
Finder _button(String label) => find.widgetWithText(AppButton, label);

Iterable<String> _botSaves(FakeSettingsRepository repo) => repo.calls.where((c) => c.startsWith('updateCustomerBot'));

void main() {
  group('a step', () {
    testWidgets('its settings change where they stand, and are saved at once', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botStep(2), size: _wide);
      final before = repo.customerBotData.staffApprovalBeforeHold;
      await tester.tap(_in('אישור צוות לפני שריון', AppSwitch));
      await settleSettings(tester);
      expect(_botSaves(repo), ['updateCustomerBot {staffApprovalBeforeHold: ${!before}}']);
    });

    testWidgets('the row of steps opens another step in its place', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.botStep(2), size: _wide);
      await tester.tap(find.descendant(of: find.byType(BotStepWay), matching: find.text('ביטול או שינוי')));
      await settleSettings(tester);
      expect(h.location, SettingsPaths.botStep(6));
      expect(find.text('ביטול או הזזה בחינם'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('חזרה'));
      await settleSettings(tester);
      expect(h.location, SettingsPaths.customerBot, reason: 'back leaves the steps, whichever were opened');
    });

    testWidgets('a wrong link is refused on the spot, and Escape closes the field without saving', (tester) async {
      final repo = FakeSettingsRepository(policyData: _noForm);
      await pumpSettings(tester, repo, at: SettingsPaths.botStep(4), size: _wide);
      await tester.tap(find.descendant(of: _line('קישור לטופס'), matching: find.text('הוספה')));
      await tester.pump();
      await tester.pump();
      final field = find.descendant(of: find.byType(BotTextEditor), matching: find.byType(EditableText));
      expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue, reason: 'whoever opened the line came to write');
      await tester.enterText(field, 'לא קישור');
      await tester.tap(_button('שמירה'));
      await tester.pump();
      expect(find.byType(BotTextEditor), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('updatePolicy')), isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.byType(BotTextEditor), findsNothing);
      expect(repo.calls.where((c) => c.startsWith('updatePolicy')), isEmpty);
    });

    testWidgets('the deposit sends only what changed, and a refused save keeps what was typed', (tester) async {
      final repo = FakeSettingsRepository(errors: {'updateCustomerBot': const AppError(code: 'x', message: 'לא נשמר, נסו שוב', status: 500)});
      await pumpSettings(tester, repo, at: SettingsPaths.botStep(4), size: _wide);
      await tester.tap(find.descendant(of: _line('סכום המקדמה'), matching: find.text('שינוי')));
      await tester.pump();
      await tester.pump();
      final fields = find.descendant(of: find.byType(BotAmountsEditor), matching: find.byType(EditableText));
      await tester.enterText(fields.at(1), '450');
      await tester.tap(_button('שמירה'));
      await settleSettings(tester);
      expect(_botSaves(repo), ['updateCustomerBot {depositSession: 450}']);
      expect(find.text('לא נשמר, נסו שוב'), findsOneWidget);
      expect(find.widgetWithText(BotAmountsEditor, '450'), findsOneWidget);

      repo.errors = const {};
      await tester.tap(_button('שמירה'));
      await settleSettings(tester);
      expect(find.byType(BotAmountsEditor), findsNothing);
      expect(repo.customerBotData.depositSession, 450);
    });

    testWidgets('at most five reminders can be chosen', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.botStep(3), size: _wide);
      await tester.tap(_in('תזכורות ללקוח', AppSelectField));
      await settleSettings(tester);
      List<AppCheckbox> boxes() => tester.widgetList<AppCheckbox>(find.byType(AppCheckbox)).toList();
      while (boxes().where((b) => b.value).length < 5) {
        await tester.tap(find.byWidget(boxes().firstWhere((b) => !b.value)));
        await tester.pump();
      }
      expect(boxes().where((b) => !b.value).map((b) => b.onChanged), everyElement(isNull));
      expect(find.text('נבחרו 5, וזה המקסימום.'), findsOneWidget);
      await tester.tap(_button('שמירה'));
      await settleSettings(tester);
      expect(repo.customerBotData.holdReminderHours, hasLength(5));
    });
  });

  group('the hours', () {
    testWidgets('each day has one field for its hours', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(customerBot: _week), at: SettingsPaths.botHours, size: _wide);
      expect(find.byType(AppTimeRangeField), findsNWidgets(2));
      expect(find.text('09:00 – 20:00'), findsNWidgets(2));
    });

    testWidgets('hours the wrong way round are not saved, and the day says why', (tester) async {
      final repo = FakeSettingsRepository(customerBot: _week);
      await pumpSettings(tester, repo, at: SettingsPaths.botHours, size: _wide);
      final field = tester.widget<AppTimeRangeField>(find.byType(AppTimeRangeField).first);
      field.onChanged(field.to, field.from);
      await settleSettings(tester);
      expect(_botSaves(repo), isEmpty);
      expect(find.text('20:00 – 09:00'), findsOneWidget, reason: 'what was chosen stays, to be put right');
      field.onChanged(field.from, field.to);
      await settleSettings(tester);
      expect(find.text('20:00 – 09:00'), findsNothing);
    });

    testWidgets('a day that changes while another is saved keeps both changes', (tester) async {
      final repo = FakeSettingsRepository(customerBot: _week);
      await pumpSettings(tester, repo, at: SettingsPaths.botHours, size: _wide);
      await tester.tap(find.byType(AppSwitch).at(0));
      await tester.tap(find.byType(AppSwitch).at(2));
      await settleSettings(tester);
      expect({for (final w in repo.customerBotData.activeHours) w.day}, {1, 2});
    });
  });

  testWidgets('an artist reads everything and changes nothing', (tester) async {
    final repo = FakeSettingsRepository(customerBot: _week);
    for (final path in _paths) {
      await pumpSettings(tester, repo, at: path, role: StaffRole.staff, size: _wide);
      expect(find.byType(AppSwitch), findsNothing, reason: path);
      expect(find.byType(AppTimeRangeField), findsNothing, reason: path);
      expect(find.byType(EditableText), findsNothing, reason: path);
      expect(find.byType(SettingsLineAction), findsNothing, reason: path);
    }
  });

  testWidgets('a page opened by its address while the page under it still loads', (tester) async {
    final gate = Completer<void>();
    final repo = FakeSettingsRepository(gates: {'customerBot': gate});
    final h = await pumpSettings(tester, repo, at: SettingsPaths.botTemplate('hold_reminder'), size: _wide);
    gate.complete();
    await settleSettings(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.bySemanticsLabel('חזרה'));
    await settleSettings(tester);
    expect(h.location, SettingsPaths.customerBot);
    expect(tester.takeException(), isNull);
  });

  group('holds in every window with long names', () {
    for (final size in _windows) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        final repo = FakeSettingsRepository(
          customerBot: _longBot,
          policyData: const StudioPolicy(
            paymentInstructions: _long,
            reviewLink: 'https://g.page/r/a-very-long-address-of-a-review-page-that-does-not-end/review',
            cancellationCutoffHours: 24,
            healthDeclarationFormUrl: 'https://forms.example.com/a-very-long-address-of-a-health-form-that-does-not-end',
            healthDeclarationValidityMonths: 12,
            depositRequired: false,
            depositAmount: null,
          ),
          faq: [for (var i = 0; i < 30; i++) FaqEntry(id: 'f$i', question: '$_long $i?', answer: _long)],
          closures: [for (var i = 1; i < 5; i++) Closure(id: 'c$i', date: '2099-05-0$i', reason: _long, isRecurring: i.isEven, fromHolidays: false)],
        );
        for (final path in _paths) {
          for (final role in [StaffRole.owner, StaffRole.staff]) {
            await pumpSettings(tester, repo, at: path, role: role, size: size);
            expect(tester.takeException(), isNull, reason: '$path as ${role.name}');
          }
        }
      });
    }
  });
}

const _noForm = StudioPolicy(
  paymentInstructions: 'ביט',
  reviewLink: null,
  cancellationCutoffHours: 24,
  healthDeclarationFormUrl: null,
  healthDeclarationValidityMonths: 12,
  depositRequired: false,
  depositAmount: null,
);

final _paths = [
  SettingsPaths.customerBot,
  for (var i = 1; i <= 7; i++) SettingsPaths.botStep(i),
  SettingsPaths.botHours,
  SettingsPaths.botStaff,
  SettingsPaths.botMessages,
  SettingsPaths.botTemplate('hold_reminder'),
  SettingsPaths.botContext,
  SettingsPaths.botFaq,
];

CustomerBotSettings _botOf({required List<BotWindow> hours, Map<String, String>? texts, String? context}) {
  const b = defaultCustomerBot;
  return CustomerBotSettings(
    level: b.level,
    scheduleMode: BotScheduleMode.customHours,
    activeHours: hours,
    staffApprovalBeforeHold: b.staffApprovalBeforeHold,
    bookingHorizonDays: b.bookingHorizonDays,
    holdHours: b.holdHours,
    holdReminderHours: b.holdReminderHours,
    requestNudgeHours: b.requestNudgeHours,
    requestAbandonHours: b.requestAbandonHours,
    waitlistOfferMinutes: b.waitlistOfferMinutes,
    waitlistExpiryDays: b.waitlistExpiryDays,
    staffIdleReminderHours: b.staffIdleReminderHours,
    proofReviewReminderHours: b.proofReviewReminderHours,
    parkUnknownQuestions: b.parkUnknownQuestions,
    parkedQuestionReminderHours: b.parkedQuestionReminderHours,
    parkedQuestionEscalateHours: b.parkedQuestionEscalateHours,
    depositConsultation: 100000,
    depositSession: 100000,
    depositTouchUp: 100000,
    texts: texts ?? b.texts,
    studioContext: context ?? b.studioContext,
  );
}

/// Sunday and Monday.
final _week = _botOf(hours: const [BotWindow(day: 0, start: '09:00', end: '20:00'), BotWindow(day: 1, start: '09:00', end: '20:00')]);

final _longBot = _botOf(
  hours: [
    for (var day = 0; day < 7; day++) ...[
      BotWindow(day: day, start: '0${day % 3 + 7}:00', end: '12:00'),
      BotWindow(day: day, start: '13:00', end: '15:30'),
      BotWindow(day: day, start: '17:00', end: '22:0${day % 3}'),
    ],
  ],
  texts: {for (final k in defaultCustomerBot.texts.keys) k: List.filled(6, _long).join('\n')},
  context: List.filled(12, _long).join('\n'),
);
