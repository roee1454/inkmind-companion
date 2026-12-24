import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'customer_bot_models.dart';
import 'settings_models.dart';

/// Everything the settings pages ask the server. The pages never see the generated DTOs.
///
/// The generated client leaves out a field that is null, so it can never *clear* a setting. The three PATCH calls that
/// need to clear one (`project-policy`, `ai`, and the policy's text fields) send a plain map, and the server's "null
/// clears it" rule applies.
class SettingsRepository {
  SettingsRepository(this._client);

  final ApiClient _client;

  InkmindApi get _api => _client.api;
  SettingsApi get _settings => _api.getSettingsApi();

  // ── studio ──

  Future<StudioInfo> studio() => guard(
    () async => _studio((await _settings.studioSettingsControllerGet()).data!),
  );

  /// [address] is left as it is when null, and cleared on the server when `''`.
  Future<StudioInfo> saveStudio({required String name, String? address}) =>
      guard(
        () async => _studio(
          (await _settings.studioSettingsControllerUpdate(
            updateStudioSettingsDto: UpdateStudioSettingsDto(
              studioName: name,
              address: address,
            ),
          )).data!,
        ),
      );

  Future<StudioInfo> removeLogo() => guard(
    () async =>
        _studio((await _settings.studioSettingsControllerRemoveLogo()).data!),
  );

  static StudioInfo _studio(StudioSettingsDtoOutput s) => StudioInfo(
    name: s.studioName,
    timezone: s.timezone,
    currency: s.currency,
    address: s.address,
    logoUrl: s.logoUrl,
  );

  // ── policy ──

  Future<StudioPolicy> policy() =>
      guard(() async => _policy((await _settings.policyControllerGet()).data!));

  /// Saves only the fields given. A text field given as `''` is cleared on the server.
  Future<StudioPolicy> updatePolicy({
    String? paymentInstructions,
    String? reviewLink,
    int? cancellationCutoffHours,
    String? healthDeclarationFormUrl,
    int? healthDeclarationValidityMonths,
    bool? depositRequired,
    int? depositAmount,
  }) => guard(
    () async => _policy(
      (await _settings.policyControllerUpdate(
        updatePolicySettingsDto: UpdatePolicySettingsDto(
          paymentInstructions: paymentInstructions,
          reviewLink: reviewLink,
          cancellationCutoffHours: cancellationCutoffHours,
          healthDeclarationFormUrl: healthDeclarationFormUrl,
          healthDeclarationValidityMonths: healthDeclarationValidityMonths,
          depositRequired: depositRequired,
          depositAmount: depositAmount,
        ),
      )).data!,
    ),
  );

  static StudioPolicy _policy(PolicySettingsDtoOutput p) => StudioPolicy(
    paymentInstructions: p.paymentInstructions,
    reviewLink: p.reviewLink,
    cancellationCutoffHours: p.cancellationCutoffHours,
    healthDeclarationFormUrl: p.healthDeclarationFormUrl,
    healthDeclarationValidityMonths: p.healthDeclarationValidityMonths,
    depositRequired: p.depositRequired,
    depositAmount: p.depositAmount,
  );

  // ── project policy ──

  Future<ProjectPolicy> projectPolicy() => guard(
    () async =>
        _projectPolicy((await _settings.projectPolicyControllerGet()).data!),
  );

  /// [changes] holds only what changed; a null value clears that decision.
  Future<ProjectPolicy> updateProjectPolicy(Map<String, Object?> changes) =>
      guard(() async {
        final response = await _client.dio.patch<Object?>(
          '/v1/settings/project-policy',
          data: changes,
        );
        return _projectPolicy(
          ProjectPolicySettingsDtoOutput.fromJson(
            Map<String, dynamic>.from(response.data! as Map),
          ),
        );
      });

  static ProjectPolicy _projectPolicy(ProjectPolicySettingsDtoOutput p) =>
      ProjectPolicy(
        touchUpPolicy: fromWire(TouchUpPolicy.values, p.touchUpPolicy?.value),
        touchUpFreeDays: p.touchUpFreeDays,
        depositApplication: fromWire(
          DepositApplication.values,
          p.depositApplication?.value,
        ),
        depositPerSession: fromWire(
          DepositPerSession.values,
          p.depositPerSession?.value,
        ),
        healingPeriodDays: p.healingPeriodDays,
        consultationFollowupDays: p.consultationFollowupDays,
        consultationLostAfterDays: p.consultationLostAfterDays,
        inquiryLostAfterDays: p.inquiryLostAfterDays,
        dormantAfterMonths: p.dormantAfterMonths,
        postProjectFeedback: fromWire(
          PostProjectFeedback.values,
          p.postProjectFeedback?.value,
        ),
        easyReviewLink: p.easyReviewLink,
      );

  // ── customer bot ──

  Future<CustomerBotSettings> customerBot() => guard(
    () async => _customerBot(
      (await _settings.customerBotSettingsControllerGet()).data!,
    ),
  );

  /// [changes] holds only what changed, by the server's keys. A plain map: the generated client leaves out a null, and a
  /// deposit is cleared by sending null. `botTexts` carries only the texts that changed.
  Future<CustomerBotSettings> updateCustomerBot(Map<String, Object?> changes) =>
      guard(() async {
        final response = await _client.dio.patch<Object?>(
          '/v1/settings/customer-bot',
          data: changes,
        );
        return _customerBot(
          CustomerBotSettingsDtoOutput.fromJson(
            Map<String, dynamic>.from(response.data! as Map),
          ),
        );
      });

  static CustomerBotSettings _customerBot(CustomerBotSettingsDtoOutput s) =>
      CustomerBotSettings(
        level: fromWire(BotLevel.values, s.botLevel.value) ?? BotLevel.off,
        scheduleMode:
            fromWire(BotScheduleMode.values, s.botScheduleMode.value) ??
            BotScheduleMode.alwaysOn,
        activeHours: [
          for (final w in s.botActiveHours)
            BotWindow(day: w.day, start: w.start, end: w.end),
        ],
        staffApprovalBeforeHold: s.staffApprovalBeforeHold,
        bookingHorizonDays: s.bookingHorizonDays,
        holdHours: s.holdHours,
        holdReminderHours: s.holdReminderHours.toList(),
        requestNudgeHours: s.requestNudgeHours,
        requestAbandonHours: s.requestAbandonHours,
        waitlistOfferMinutes: s.waitlistOfferMinutes,
        waitlistExpiryDays: s.waitlistExpiryDays,
        staffIdleReminderHours: s.staffIdleReminderHours,
        proofReviewReminderHours: s.proofReviewReminderHours,
        parkUnknownQuestions: s.parkUnknownQuestions,
        parkedQuestionReminderHours: s.parkedQuestionReminderHours,
        parkedQuestionEscalateHours: s.parkedQuestionEscalateHours,
        depositConsultation: s.depositConsultation,
        depositSession: s.depositSession,
        depositTouchUp: s.depositTouchUp,
        studioContext: s.botContext,
        texts: {
          'slotConfirmation': s.botTexts.slotConfirmation,
          'depositNotice': s.botTexts.depositNotice,
          'healthFormRequest': s.botTexts.healthFormRequest,
          'paymentDetails': s.botTexts.paymentDetails,
          'bookingConfirmed': s.botTexts.bookingConfirmed,
          'holdReminder': s.botTexts.holdReminder,
          'holdExpired': s.botTexts.holdExpired,
          'appointmentReminder': s.botTexts.appointmentReminder,
          'studioCancelled': s.botTexts.studioCancelled,
          'staffHoldAck': s.botTexts.staffHoldAck,
        },
      );

  // ── WhatsApp ──

  /// What anyone may read (is the line connected, which templates are approved) plus, for admins, the diagnostics.
  /// A failure of the diagnostics alone does not fail the page.
  Future<WhatsAppOverview> whatsapp({required bool admin}) => guard(() async {
    final api = _api.getWhatsappApi();
    final status = (await api.whatsAppStaffControllerStatus()).data!;
    final listed = (await api.whatsAppStaffControllerList()).data!;
    final templates = listed.templates;
    WhatsAppDetails? details;
    var errors = <WhatsAppError>[];
    var detailsFailed = false;
    if (admin) {
      try {
        final d = (await api.whatsAppDiagnosticsControllerSettings()).data!;
        details = WhatsAppDetails(
          phoneNumberId: d.phoneNumberId,
          businessAccountId: d.businessAccountId,
          hasAccessToken: d.hasAccessToken,
          hasAppSecret: d.hasAppSecret,
          hasVerifyToken: d.hasVerifyToken,
        );
        errors = [
          for (final e
              in (await api.whatsAppDiagnosticsControllerErrorLog()).data!)
            WhatsAppError(
              id: e.id,
              source: e.source_.value,
              message: e.message,
              createdAt: e.createdAt,
            ),
        ];
      } catch (_) {
        // Diagnostics are a detail of the page.
        detailsFailed = true;
      }
    }
    return WhatsAppOverview(
      status: WhatsAppStatus(configured: status.configured),
      templates: [
        for (final t in templates)
          WhatsAppTemplate(
            id: t.id,
            name: t.name,
            key: t.key,
            custom: t.custom,
            language: t.language,
            displayName: t.displayName,
            category: t.category,
            status: t.status,
            bodyText: t.bodyText,
            step: t.step,
          ),
      ],
      catalog: [
        for (final c in listed.catalog)
          BotTemplate(
            name: c.name,
            label: c.displayName,
            when: c.description,
            step: c.step,
            approvedLanguages: c.approvedLanguages.toList(),
          ),
      ],
      details: details,
      errors: errors,
      detailsFailed: detailsFailed,
    );
  });

  /// A live check against Meta. Fails with the server's message (`whatsapp_not_configured`, `whatsapp_connection_failed`).
  Future<WhatsAppTestResult> testWhatsapp() => guard(() async {
    final r =
        (await _api
                .getWhatsappApi()
                .whatsAppDiagnosticsControllerTestConnection())
            .data!;
    return WhatsAppTestResult(
      displayPhoneNumber: r.displayPhoneNumber,
      verifiedName: r.verifiedName,
    );
  });

  // ── Google Calendar ──

  Future<List<CalendarConnection>> calendarConnections() => guard(() async {
    final all =
        (await _api
                .getGoogleCalendarApi()
                .googleCalendarControllerConnections())
            .data!;
    return [
      for (final c in all)
        CalendarConnection(
          staffId: c.staffId,
          staffName: c.staffName,
          email: c.email,
          connectedAt: c.connectedAt,
        ),
    ];
  });

  /// The Google page the member approves access on. Opening it is the caller's job. Fails with `google_not_configured` while the server has no Google credentials.
  Future<String> calendarAuthUrl(String staffId) => guard(
    () async =>
        (await _api.getGoogleCalendarApi().googleCalendarControllerConnect(
          staffId: staffId,
        )).data!.authUrl,
  );

  Future<void> disconnectCalendar(String staffId) => guard(
    () async => _api.getGoogleCalendarApi().googleCalendarControllerDisconnect(
      staffId: staffId,
    ),
  );

  // ── closures ──

  Future<List<Closure>> closures() => guard(
    () async => [
      for (final c
          in (await _api.getClosuresApi().closuresControllerList()).data!)
        _closure(c),
    ],
  );

  Future<Closure> addClosure({
    required String date,
    String? reason,
    bool recurring = false,
  }) => guard(
    () async => _closure(
      (await _api.getClosuresApi().closuresControllerCreate(
        createClosureDto: CreateClosureDto(
          date: date,
          reason: reason,
          isRecurring: recurring,
        ),
      )).data!,
    ),
  );

  Future<Closure> updateClosure(String id, {String? date, String? reason}) =>
      guard(
        () async => _closure(
          (await _api.getClosuresApi().closuresControllerUpdate(
            id: id,
            updateClosureDto: UpdateClosureDto(date: date, reason: reason),
          )).data!,
        ),
      );

  Future<void> removeClosure(String id) =>
      guard(() async => _api.getClosuresApi().closuresControllerRemove(id: id));

  /// The Jewish holidays, each once (Hebcal), with whether the studio is closed for them every year. Fails with 502 when the source is down.
  Future<List<Holiday>> holidays({bool includeMinor = false}) =>
      guard(() async {
        final all = (await _api.getClosuresApi().closuresControllerHolidays(
          includeMinor: includeMinor ? 'true' : 'false',
        )).data!;
        return [for (final h in all) _holiday(h)];
      });

  /// Closes the studio for a holiday in every year; the server adds a closure for each of its days.
  Future<Holiday> closeHoliday(String key) => guard(
    () async => _holiday(
      (await _api.getClosuresApi().closuresControllerCloseHoliday(key: key))
          .data!,
    ),
  );

  /// Stops closing for a holiday and removes its closures in every year.
  Future<void> openHoliday(String key) => guard(
    () async => _api.getClosuresApi().closuresControllerOpenHoliday(key: key),
  );

  static Holiday _holiday(HolidayDtoOutput h) => Holiday(
    key: h.key,
    title: h.title,
    hebrew: h.hebrew,
    date: h.date,
    days: h.days,
    minor: h.minor,
    closed: h.closed,
  );

  static Closure _closure(ClosureDtoOutput c) => Closure(
    id: c.id,
    date: c.date,
    reason: c.reason,
    isRecurring: c.isRecurring,
    fromHolidays: c.source_ == ClosureDtoOutputSource_Enum.hebcal,
    holidayKey: c.holidayKey,
  );

  // ── FAQ ──

  Future<List<FaqEntry>> faq() => guard(
    () async => [
      for (final f in (await _api.getFaqApi().faqControllerList()).data!)
        _faq(f),
    ],
  );

  Future<FaqEntry> addFaq({required String question, required String answer}) =>
      guard(
        () async => _faq(
          (await _api.getFaqApi().faqControllerCreate(
            faqInputDto: FaqInputDto(question: question, answer: answer),
          )).data!,
        ),
      );

  Future<FaqEntry> updateFaq(
    String id, {
    required String question,
    required String answer,
  }) => guard(
    () async => _faq(
      (await _api.getFaqApi().faqControllerUpdate(
        id: id,
        faqInputDto: FaqInputDto(question: question, answer: answer),
      )).data!,
    ),
  );

  Future<void> removeFaq(String id) =>
      guard(() async => _api.getFaqApi().faqControllerRemove(id: id));

  // ── AI access tokens ──
  // Plain calls: the generated client is not regenerated for every route, and these three are small.

  Future<List<AccessToken>> accessTokens() => guard(() async {
    final r = await _client.dio.get<Object?>('/v1/access-tokens');
    return [
      for (final j in r.data! as List)
        AccessToken.fromJson(Map<String, dynamic>.from(j as Map)),
    ];
  });

  /// Makes a token named [name] that may do what [access] says. It stops working after [expiresInDays] days; without it, never.
  Future<CreatedAccessToken> createAccessToken({
    required String name,
    required AiAccess access,
    int? expiresInDays,
  }) => guard(() async {
    final r = await _client.dio.post<Object?>(
      '/v1/access-tokens',
      data: {'name': name, 'access': access.name, 'expiresInDays': ?expiresInDays},
    );
    final j = Map<String, dynamic>.from(r.data! as Map);
    return CreatedAccessToken(
      token: AccessToken.fromJson(j),
      secret: j['token'] as String,
    );
  });

  Future<void> revokeAccessToken(String id) => guard(() async {
    await _client.dio.delete<Object?>('/v1/access-tokens/$id');
  });

  static FaqEntry _faq(FaqDtoOutput f) =>
      FaqEntry(id: f.id, question: f.question, answer: f.answer);
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(apiClientProvider)),
);
