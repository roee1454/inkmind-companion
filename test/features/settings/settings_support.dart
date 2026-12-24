import '../../support/finders.dart';

import 'dart:async';

import 'package:companion/features/onboarding/data/setup_repository.dart';
import 'package:companion/features/onboarding/state/setup_state.dart';
import 'package:companion/app/display_look.dart';
import 'package:companion/core/auth/passkeys/passkey_service.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/core/platform/microphone_permission.dart';
import 'package:companion/core/platform/notification_permission.dart';

import '../notifications/notification_permission_fake.dart' show FakeMicrophone;

import 'package:companion/core/platform/url_opener.dart';
import 'package:companion/features/settings/data/customer_bot_models.dart';
import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/data/settings_repository.dart';
import 'package:companion/features/settings/data/template_wordings_repository.dart';
import 'package:companion/features/settings/screens/closures_screen.dart';
import 'package:companion/features/settings/settings_routes.dart';
import 'package:companion/features/settings/state/dev_tools_state.dart';
import 'package:companion/features/settings/state/settings_state.dart';
import 'package:companion/features/team/data/team_repository.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';
import '../../support/passkey_fakes.dart';
import '../team/team_support.dart';
import 'wordings_support.dart';

const _plainPolicy = StudioPolicy(
  paymentInstructions: 'ביט: 050-1234567',
  reviewLink: null,
  cancellationCutoffHours: 24,
  healthDeclarationFormUrl: null,
  healthDeclarationValidityMonths: 12,
  depositRequired: true,
  depositAmount: 300,
);

/// An in-memory server for the settings pages: answers like the real one for the cases the tests need (a deposit
/// without an amount is refused, an unreachable section fails) and records what was asked.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({
    this.studioInfo = const StudioInfo(
      name: 'INK MIND',
      timezone: 'Asia/Jerusalem',
      currency: 'ILS',
      address: null,
      logoUrl: null,
    ),
    this.policyData = _plainPolicy,
    this.projectPolicyData = const ProjectPolicy(
      touchUpPolicy: TouchUpPolicy.freeWithinDays,
      touchUpFreeDays: 30,
    ),
    this.whatsappConfigured = true,
    this.whatsappErrors,
    this.whatsappDetailsFail = false,
    CustomerBotSettings? customerBot,
    List<Closure>? closures,
    List<FaqEntry>? faq,
    List<AccessToken>? tokens,
    List<CalendarConnection>? calendars,
    this.errors = const {},
    this.gates = const {},
  }) : closureList =
           closures ??
           [
             const Closure(
               id: 'c1',
               date: '2099-05-01',
               reason: 'חופשה',
               isRecurring: false,
               fromHolidays: false,
             ),
           ],
       customerBotData = customerBot ?? defaultCustomerBot,
       faqList =
           faq ??
           [
             const FaqEntry(
               id: 'f1',
               question: 'כמה כואב?',
               answer: 'תלוי במיקום.',
             ),
           ],
       calendarList = calendars ?? [],
       tokenList = tokens ?? [];

  StudioInfo studioInfo;
  StudioPolicy policyData;
  ProjectPolicy projectPolicyData;
  bool whatsappConfigured;

  /// In place of the one error of a connected line.
  List<WhatsAppError>? whatsappErrors;

  /// The diagnostics fail while the rest of the page loads.
  bool whatsappDetailsFail;
  CustomerBotSettings customerBotData;
  final List<Closure> closureList;
  final List<FaqEntry> faqList;
  final List<CalendarConnection> calendarList;
  final List<AccessToken> tokenList;

  /// Sections that fail, by name (`studio`, `policy`, `projectPolicy`, `bot`, `whatsapp`, `calendar`, `closures`, `faq`, `holidays`, `testWhatsapp`, `calendarAuth`, `updateCustomerBot`).
  Map<String, AppError> errors;

  /// Sections that wait until their completer finishes, by the same names.
  Map<String, Completer<void>> gates;

  final calls = <String>[];
  var _seq = 0;

  Future<void> _enter(String section) async {
    calls.add(section);
    final gate = gates[section];
    if (gate != null) await gate.future;
    final error = errors[section];
    if (error != null) throw error;
  }

  @override
  Future<List<AccessToken>> accessTokens() async {
    await _enter('accessTokens');
    return List.of(tokenList);
  }

  @override
  Future<CreatedAccessToken> createAccessToken({
    required String name,
    required AiAccess access,
    int? expiresInDays,
  }) async {
    await _enter('createAccessToken');
    calls.add('createAccessToken $name access=${access.name} days=$expiresInDays');
    final token = AccessToken(
      id: 't${++_seq}',
      name: name,
      prefix: 'ink_Ab12',
      createdAt: DateTime.now(),
      access: access,
    );
    tokenList.insert(0, token);
    return CreatedAccessToken(token: token, secret: 'ink_secret${token.id}');
  }

  @override
  Future<void> revokeAccessToken(String id) async {
    await _enter('revokeAccessToken');
    calls.add('revokeAccessToken $id');
    final i = tokenList.indexWhere((t) => t.id == id);
    final t = tokenList[i];
    tokenList[i] = AccessToken(
      id: t.id,
      name: t.name,
      prefix: t.prefix,
      createdAt: t.createdAt,
      access: t.access,
      lastUsedAt: t.lastUsedAt,
      revokedAt: DateTime.now(),
    );
  }

  @override
  Future<StudioInfo> studio() async {
    await _enter('studio');
    return studioInfo;
  }

  @override
  Future<StudioInfo> saveStudio({required String name, String? address}) async {
    calls.add('studio $name, address ${address ?? 'unchanged'}');
    return studioInfo = StudioInfo(
      name: name,
      timezone: studioInfo.timezone,
      currency: studioInfo.currency,
      address: address == null
          ? studioInfo.address
          : (address.isEmpty ? null : address),
      logoUrl: studioInfo.logoUrl,
    );
  }

  @override
  Future<StudioInfo> removeLogo() async {
    calls.add('removeLogo');
    return studioInfo = StudioInfo(
      name: studioInfo.name,
      timezone: studioInfo.timezone,
      currency: studioInfo.currency,
      address: studioInfo.address,
      logoUrl: null,
    );
  }

  @override
  Future<StudioPolicy> policy() async {
    await _enter('policy');
    return policyData;
  }

  @override
  Future<StudioPolicy> updatePolicy({
    String? paymentInstructions,
    String? reviewLink,
    int? cancellationCutoffHours,
    String? healthDeclarationFormUrl,
    int? healthDeclarationValidityMonths,
    bool? depositRequired,
    int? depositAmount,
  }) async {
    calls.add(
      'updatePolicy payment=$paymentInstructions review=$reviewLink cancel=$cancellationCutoffHours form=$healthDeclarationFormUrl '
      'validity=$healthDeclarationValidityMonths deposit=$depositRequired amount=$depositAmount',
    );
    final p = policyData;
    String? text(String? v, String? old) =>
        v == null ? old : (v.trim().isEmpty ? null : v.trim());
    final next = StudioPolicy(
      paymentInstructions: text(paymentInstructions, p.paymentInstructions),
      reviewLink: text(reviewLink, p.reviewLink),
      cancellationCutoffHours:
          cancellationCutoffHours ?? p.cancellationCutoffHours,
      healthDeclarationFormUrl: text(
        healthDeclarationFormUrl,
        p.healthDeclarationFormUrl,
      ),
      healthDeclarationValidityMonths:
          healthDeclarationValidityMonths ?? p.healthDeclarationValidityMonths,
      depositRequired: depositRequired ?? p.depositRequired,
      depositAmount: depositAmount ?? p.depositAmount,
    );
    if (next.depositRequired && (next.depositAmount ?? 0) <= 0) {
      throw const AppError(
        code: 'deposit_amount_required',
        message: 'כשמקדמה נדרשת, צריך לקבוע את הסכום שלה.',
        status: 400,
      );
    }
    return policyData = next;
  }

  @override
  Future<ProjectPolicy> projectPolicy() async {
    await _enter('projectPolicy');
    return projectPolicyData;
  }

  @override
  Future<ProjectPolicy> updateProjectPolicy(
    Map<String, Object?> changes,
  ) async {
    calls.add('updateProjectPolicy $changes');
    final p = projectPolicyData;
    T? pick<T>(String key, T? old) =>
        changes.containsKey(key) ? changes[key] as T? : old;
    return projectPolicyData = ProjectPolicy(
      touchUpPolicy: changes.containsKey('touchUpPolicy')
          ? fromWire(TouchUpPolicy.values, changes['touchUpPolicy'] as String?)
          : p.touchUpPolicy,
      touchUpFreeDays: pick<int>('touchUpFreeDays', p.touchUpFreeDays),
      depositApplication: changes.containsKey('depositApplication')
          ? fromWire(
              DepositApplication.values,
              changes['depositApplication'] as String?,
            )
          : p.depositApplication,
      depositPerSession: changes.containsKey('depositPerSession')
          ? fromWire(
              DepositPerSession.values,
              changes['depositPerSession'] as String?,
            )
          : p.depositPerSession,
      healingPeriodDays: pick<int>('healingPeriodDays', p.healingPeriodDays),
      consultationFollowupDays: pick<int>(
        'consultationFollowupDays',
        p.consultationFollowupDays,
      ),
      consultationLostAfterDays: pick<int>(
        'consultationLostAfterDays',
        p.consultationLostAfterDays,
      ),
      inquiryLostAfterDays: pick<int>(
        'inquiryLostAfterDays',
        p.inquiryLostAfterDays,
      ),
      dormantAfterMonths: pick<int>('dormantAfterMonths', p.dormantAfterMonths),
      postProjectFeedback: changes.containsKey('postProjectFeedback')
          ? fromWire(
              PostProjectFeedback.values,
              changes['postProjectFeedback'] as String?,
            )
          : p.postProjectFeedback,
      easyReviewLink: pick<String>('easyReviewLink', p.easyReviewLink),
    );
  }

  @override
  Future<CustomerBotSettings> customerBot() async {
    await _enter('customerBot');
    return customerBotData;
  }

  @override
  Future<CustomerBotSettings> updateCustomerBot(
    Map<String, Object?> changes,
  ) async {
    calls.add('updateCustomerBot $changes');
    final refused = errors['updateCustomerBot'];
    if (refused != null) throw refused;
    final b = customerBotData;
    int? deposit(String key, int? old) =>
        changes.containsKey(key) ? changes[key] as int? : old;
    return customerBotData = CustomerBotSettings(
      level: changes.containsKey('botLevel')
          ? BotLevel.values.firstWhere((e) => e.wire == changes['botLevel'])
          : b.level,
      scheduleMode: changes.containsKey('botScheduleMode')
          ? BotScheduleMode.values.firstWhere(
              (e) => e.wire == changes['botScheduleMode'],
            )
          : b.scheduleMode,
      activeHours: changes.containsKey('botActiveHours')
          ? [
              for (final w in changes['botActiveHours']! as List)
                BotWindow(
                  day: (w as Map)['day'] as int,
                  start: w['start'] as String,
                  end: w['end'] as String,
                ),
            ]
          : b.activeHours,
      staffApprovalBeforeHold:
          changes['staffApprovalBeforeHold'] as bool? ??
          b.staffApprovalBeforeHold,
      bookingHorizonDays:
          changes['bookingHorizonDays'] as int? ?? b.bookingHorizonDays,
      holdHours: changes['holdHours'] as int? ?? b.holdHours,
      holdReminderHours: changes.containsKey('holdReminderHours')
          ? (changes['holdReminderHours']! as List).cast<int>()
          : b.holdReminderHours,
      requestNudgeHours:
          changes['requestNudgeHours'] as int? ?? b.requestNudgeHours,
      requestAbandonHours:
          changes['requestAbandonHours'] as int? ?? b.requestAbandonHours,
      waitlistOfferMinutes:
          changes['waitlistOfferMinutes'] as int? ?? b.waitlistOfferMinutes,
      waitlistExpiryDays:
          changes['waitlistExpiryDays'] as int? ?? b.waitlistExpiryDays,
      staffIdleReminderHours:
          changes['staffIdleReminderHours'] as int? ?? b.staffIdleReminderHours,
      proofReviewReminderHours:
          changes['proofReviewReminderHours'] as int? ??
          b.proofReviewReminderHours,
      parkUnknownQuestions: changes['parkUnknownQuestions'] as bool? ?? b.parkUnknownQuestions,
      parkedQuestionReminderHours: changes['parkedQuestionReminderHours'] as int? ?? b.parkedQuestionReminderHours,
      parkedQuestionEscalateHours: changes['parkedQuestionEscalateHours'] as int? ?? b.parkedQuestionEscalateHours,
      depositConsultation: deposit(
        'depositConsultation',
        b.depositConsultation,
      ),
      depositSession: deposit('depositSession', b.depositSession),
      depositTouchUp: deposit('depositTouchUp', b.depositTouchUp),
      texts: {
        ...b.texts,
        ...?(changes['botTexts'] as Map?)?.cast<String, String>(),
      },
      studioContext: changes['botContext'] as String? ?? b.studioContext,
    );
  }

  @override
  Future<WhatsAppOverview> whatsapp({required bool admin}) async {
    await _enter('whatsapp');
    return WhatsAppOverview(
      status: WhatsAppStatus(configured: whatsappConfigured),
      templates: whatsappConfigured
          ? const [
              WhatsAppTemplate(
                id: 't1',
                name: 'hold_reminder',
                displayName: 'תזכורת לשריון',
                category: 'UTILITY',
                status: 'APPROVED',
                bodyText: 'שלום {{1}}',
              ),
              WhatsAppTemplate(
                id: 't2',
                displayName: 'מבצע ישן',
                category: 'MARKETING',
                status: 'REJECTED',
                bodyText: 'מבצע',
              ),
            ]
          : const [],
      catalog: whatsappConfigured
          ? const [
              BotTemplate(
                name: 'booking_nudge',
                label: 'תזכורת אחרי שקט',
                when: 'כשהלקוח לא ענה בזמן שנקבע.',
                step: 1,
                approvedLanguages: [],
              ),
              BotTemplate(
                name: 'hold_reminder',
                label: 'תזכורת לשריון',
                when: 'במקום ההודעה הקבועה, אחרי 24 שעות שקט.',
                step: 3,
                approvedLanguages: ['he', 'en'],
              ),
            ]
          : const [],
      detailsFailed: admin && whatsappDetailsFail,
      details: admin && whatsappConfigured && !whatsappDetailsFail
          ? const WhatsAppDetails(
              phoneNumberId: '1012345',
              businessAccountId: '1098765',
              hasAccessToken: true,
              hasAppSecret: true,
              hasVerifyToken: false,
            )
          : null,
      errors: admin && whatsappConfigured && !whatsappDetailsFail
          ? whatsappErrors ?? [
              WhatsAppError(
                id: 'e1',
                source: 'test_connection',
                message: 'בדיקת החיבור נכשלה',
                createdAt: DateTime.now(),
              ),
            ]
          : const [],
    );
  }

  @override
  Future<WhatsAppTestResult> testWhatsapp() async {
    await _enter('testWhatsapp');
    return const WhatsAppTestResult(
      displayPhoneNumber: '+972 50-123-4567',
      verifiedName: 'INK MIND',
    );
  }

  @override
  Future<List<CalendarConnection>> calendarConnections() async {
    await _enter('calendar');
    return [...calendarList];
  }

  @override
  Future<String> calendarAuthUrl(String staffId) async {
    await _enter('calendarAuth');
    return 'https://accounts.google.test/auth?staff=$staffId';
  }

  @override
  Future<void> disconnectCalendar(String staffId) async {
    calls.add('disconnectCalendar $staffId');
    calendarList.removeWhere((c) => c.staffId == staffId);
  }

  @override
  Future<List<Closure>> closures() async {
    await _enter('closures');
    return [...closureList];
  }

  @override
  Future<Closure> addClosure({
    required String date,
    String? reason,
    bool recurring = false,
  }) async {
    calls.add('addClosure $date $reason recurring=$recurring');
    final c = Closure(
      id: 'new${++_seq}',
      date: date,
      reason: reason,
      isRecurring: recurring,
      fromHolidays: false,
    );
    closureList.add(c);
    return c;
  }

  @override
  Future<Closure> updateClosure(
    String id, {
    String? date,
    String? reason,
  }) async {
    calls.add('updateClosure $id date=$date reason=$reason');
    final i = closureList.indexWhere((c) => c.id == id);
    final old = closureList[i];
    return closureList[i] = Closure(
      id: id,
      date: date ?? old.date,
      reason: reason ?? old.reason,
      isRecurring: old.isRecurring,
      fromHolidays: old.fromHolidays,
      holidayKey: old.holidayKey,
    );
  }

  @override
  Future<void> removeClosure(String id) async {
    calls.add('removeClosure $id');
    closureList.removeWhere((c) => c.id == id);
  }

  /// The holidays the fake serves: two days of Rosh Hashana and one of Yom Kippur, and a minor one.
  static const _holidayDays = {
    'rosh-hashana': ['2099-09-12', '2099-09-13'],
    'yom-kippur': ['2099-09-21'],
    'tu-bishvat': ['2099-01-23'],
  };
  static const _holidayNames = {
    'rosh-hashana': 'ראש השנה',
    'yom-kippur': 'יום כיפור',
    'tu-bishvat': 'ט״ו בשבט',
  };

  Holiday _holiday(String key) {
    final days = _holidayDays[key]!;
    return Holiday(
      key: key,
      title: key,
      hebrew: _holidayNames[key]!,
      date: days.first,
      days: days.length,
      minor: key == 'tu-bishvat',
      closed: closureList.any((c) => c.holidayKey == key),
    );
  }

  @override
  Future<List<Holiday>> holidays({bool includeMinor = false}) async {
    calls.add('holidays minor=$includeMinor');
    await _enter('holidays');
    return [
      for (final k in _holidayDays.keys)
        if (includeMinor ||
            k != 'tu-bishvat' ||
            closureList.any((c) => c.holidayKey == k))
          _holiday(k),
    ];
  }

  @override
  Future<Holiday> closeHoliday(String key) async {
    calls.add('closeHoliday $key');
    await _enter('holidays');
    if (!closureList.any((c) => c.holidayKey == key)) {
      for (final d in _holidayDays[key]!) {
        closureList.add(
          Closure(
            id: 'new${++_seq}',
            date: d,
            reason: _holidayNames[key],
            isRecurring: false,
            fromHolidays: true,
            holidayKey: key,
          ),
        );
      }
    }
    return _holiday(key);
  }

  @override
  Future<void> openHoliday(String key) async {
    calls.add('openHoliday $key');
    closureList.removeWhere((c) => c.holidayKey == key);
  }

  @override
  Future<List<FaqEntry>> faq() async {
    await _enter('faq');
    return [...faqList];
  }

  @override
  Future<FaqEntry> addFaq({
    required String question,
    required String answer,
  }) async {
    calls.add('addFaq $question');
    final f = FaqEntry(id: 'nf${++_seq}', question: question, answer: answer);
    faqList.add(f);
    return f;
  }

  @override
  Future<FaqEntry> updateFaq(
    String id, {
    required String question,
    required String answer,
  }) async {
    calls.add('updateFaq $id');
    final i = faqList.indexWhere((f) => f.id == id);
    return faqList[i] = FaqEntry(id: id, question: question, answer: answer);
  }

  @override
  Future<void> removeFaq(String id) async {
    calls.add('removeFaq $id');
    faqList.removeWhere((f) => f.id == id);
  }
}

/// The bot's settings as a new studio has them: supervised, always on.
const defaultCustomerBot = CustomerBotSettings(
  level: BotLevel.supervised,
  scheduleMode: BotScheduleMode.alwaysOn,
  activeHours: [],
  staffApprovalBeforeHold: true,
  bookingHorizonDays: 90,
  holdHours: 48,
  holdReminderHours: [12, 24],
  requestNudgeHours: 24,
  requestAbandonHours: 168,
  waitlistOfferMinutes: 120,
  waitlistExpiryDays: 60,
  staffIdleReminderHours: 4,
  proofReviewReminderHours: 4,
  depositConsultation: null,
  depositSession: 300,
  depositTouchUp: null,
  texts: {
    'slotConfirmation': 'רק מוודא: {kind} עם {artist}, יום {weekday} {date} בשעה {time}. מאשר/ת?',
    'depositNotice': 'תתבקש מקדמה של {deposit}.',
    'healthFormRequest': 'שריינתי לך את המועד. הצהרת בריאות: {link}',
    'paymentDetails':
        'המקדמה היא {deposit}. אפשר לשלם כך: {paymentInstructions}.',
    'bookingConfirmed':
        'התור נקבע! {kind} עם {artist}, יום {weekday} {date} בשעה {time}.',
    'holdReminder': 'המועד ביום {weekday} {date} ישתחרר בעוד {hoursLeft} שעות.',
    'holdExpired': 'המועד ביום {weekday} {date} שוחרר.',
    'studioCancelled': 'התור שלך ביום {weekday} {date} בוטל. מצטערים.',
    'appointmentReminder':
        'נתראה ביום {weekday} {date} בשעה {time} עם {artist}.',
    'staffHoldAck': 'קיבלתי, ההודעה אצל הצוות.',
  },
);

SettingsViewer viewerOf({StaffRole role = StaffRole.owner}) => SettingsViewer(
  id: 's1',
  name: 'דנה כהן',
  email: 'dana@studio.com',
  role: role,
);

/// The dev-only reset calls: off unless a test turns them on, and it records what was reset.
class FakeDevTools implements DevToolsRepository {
  FakeDevTools({this.isEnabled = false});

  final bool isEnabled;
  final resets = <DevResetScope>[];

  @override
  Future<bool> enabled() async => isEnabled;

  @override
  Future<void> reset(DevResetScope scope) async => resets.add(scope);
}

/// The studio setup as the server would answer it; skipping a step marks it dismissed.
class FakeSetupController extends SetupController {
  FakeSetupController(this.initial);

  final StudioSetup? initial;
  final skipped = <SetupStepId>[];

  @override
  Future<StudioSetup> build() async => initial ?? studioSetupOf(const {});

  @override
  Future<void> skip(SetupStepId id) async {
    skipped.add(id);
    final s = state.requireValue;
    state = AsyncData(studioSetupOf({for (final x in s.steps) x.id: x.done}, skipped: {...s.skipped.map((x) => x.id), id}));
  }

  @override
  Future<void> hide() async {}
}

/// A setup with the given steps done (every other step open) and [skipped] skipped, worked out as the server does.
StudioSetup studioSetupOf(Map<SetupStepId, bool> done, {Set<SetupStepId> skipped = const {}, bool cardDismissed = false}) {
  const stages = {
    SetupStepId.whatsapp: 1,
    SetupStepId.workHours: 1,
    SetupStepId.googleCalendar: 1,
    SetupStepId.payment: 1,
    SetupStepId.faq: 2,
    SetupStepId.healthForm: 2,
    SetupStepId.policies: 2,
    SetupStepId.closures: 2,
    SetupStepId.portfolio: 2,
    SetupStepId.team: 3,
    SetupStepId.notifications: 3,
    SetupStepId.reviewLink: 3,
  };
  final steps = [
    for (final e in stages.entries)
      SetupStepState(id: e.key, stage: e.value, done: done[e.key] ?? false, dismissed: e.value > 1 && skipped.contains(e.key)),
  ];
  final open = steps.where((s) => s.open).map((s) => s.stage);
  return StudioSetup(
    steps: steps,
    stage: open.isEmpty ? null : open.reduce((a, b) => a < b ? a : b),
    botReady: steps.where((s) => s.stage == 1).every((s) => s.done),
    cardDismissed: cardDismissed,
  );
}

/// What the pumped settings area is: where the router currently is, the container and the pushed pages' recorder.
class SettingsHarness {
  SettingsHarness(this.container, this.router, this.opener);

  final ProviderContainer container;
  final GoRouter router;
  final FakeUrlOpener opener;

  String get location => topLocation(router).toString();
}

/// Pumps the settings routes on a phone-sized view, in Hebrew, starting at [at]. `/team` is a stub and `/closures`
/// the real page, as in the app. The team is the viewer alone unless [team] says otherwise.
Future<SettingsHarness> pumpSettings(
  WidgetTester tester,
  FakeSettingsRepository repo, {
  String at = '/settings',
  StaffRole role = StaffRole.owner,
  Size size = const Size(390, 844),
  bool settle = true,
  NotificationPermissionService? notifications,
  FakeDevTools? devTools,
  FakePasskeys? passkeys,
  MicrophonePermissionService? microphone,
  StudioSetup? setup,
  FakeTeamRepository? team,
  FakeTemplateWordings? wordings,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final opener = FakeUrlOpener();
  final container = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repo),
      settingsViewerProvider.overrideWithValue(viewerOf(role: role)),
      teamRepositoryProvider.overrideWithValue(team ?? FakeTeamRepository(members: [member('s1', 'דנה כהן', role: role)])),
      templateWordingsRepositoryProvider.overrideWithValue(
        wordings ?? FakeTemplateWordings(canSubmit: repo.whatsappConfigured, templates: repo.whatsappConfigured ? null : const []),
      ),
      devToolsRepositoryProvider.overrideWithValue(devTools ?? FakeDevTools()),
      urlOpenerProvider.overrideWithValue(opener),
      passkeyPlatformProvider.overrideWithValue(
        passkeys ?? FakePasskeys(supported: false),
      ),
      passkeyRepositoryProvider.overrideWithValue(
        passkeys ?? FakePasskeys(supported: false),
      ),
      if (notifications != null)
        notificationPermissionServiceProvider.overrideWithValue(notifications),
      microphonePermissionServiceProvider.overrideWithValue(
        microphone ?? FakeMicrophone(MicrophonePermission.granted),
      ),
      setupProvider.overrideWith(() => FakeSetupController(setup)),
      visibleSetupProvider.overrideWith(
        (ref) => setup == null || setup.stage == null || setup.cardDismissed
            ? null
            : ref.watch(setupProvider).value,
      ),
    ],
  );
  addTearDown(container.dispose);
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: at,
    routes: [
      settingsRoute(rootKey),
      // The computer's frame says that its pages stand on the card look's ground.
      if (size.width < Breakpoints.desktop)
        closuresRoute()
      else
        GoRoute(path: '/closures', builder: (_, _) => const DeskScope(desk: Desk.page, child: ClosuresScreen())),
      GoRoute(path: '/team', builder: (_, _) => const Text('team-page')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => ValueListenableBuilder(
          valueListenable: container.read(displayLookProvider),
          builder: (context, look, app) => DisplayScope(look: look, child: app!),
          child: child,
        ),
      ),
    ),
  );
  if (settle) await settleSettings(tester);
  return SettingsHarness(container, router, opener);
}

/// Skeletons pulse forever, so pumpAndSettle would never return: advance a fixed time instead.
Future<void> settleSettings(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The save bar slides in once a field changed; this waits for it and presses "save".
Future<void> tapSave(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.widgetWithText(AppButton, 'שמירה'));
}
