// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem_details_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProblemDetailsDto _$ProblemDetailsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProblemDetailsDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'title', 'status', 'code', 'instance'],
      );
      final val = ProblemDetailsDto(
        type: $checkedConvert('type', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        status: $checkedConvert('status', (v) => (v as num).toInt()),
        code: $checkedConvert(
          'code',
          (v) => $enumDecode(
            _$ProblemDetailsDtoCodeEnumEnumMap,
            v,
            unknownValue: ProblemDetailsDtoCodeEnum.unknownDefaultOpenApi,
          ),
        ),
        detail: $checkedConvert('detail', (v) => v as String?),
        instance: $checkedConvert('instance', (v) => v as String),
        errors: $checkedConvert(
          'errors',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => ProblemDetailsDtoErrorsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ProblemDetailsDtoToJson(ProblemDetailsDto instance) =>
    <String, dynamic>{
      'type': instance.type,
      'title': instance.title,
      'status': instance.status,
      'code': _$ProblemDetailsDtoCodeEnumEnumMap[instance.code]!,
      'detail': ?instance.detail,
      'instance': instance.instance,
      'errors': ?instance.errors?.map((e) => e.toJson()).toList(),
    };

const _$ProblemDetailsDtoCodeEnumEnumMap = {
  ProblemDetailsDtoCodeEnum.accessTokenNotFound: 'access_token_not_found',
  ProblemDetailsDtoCodeEnum.accountInactive: 'account_inactive',
  ProblemDetailsDtoCodeEnum.appointmentNotFound: 'appointment_not_found',
  ProblemDetailsDtoCodeEnum.artistNotAvailable: 'artist_not_available',
  ProblemDetailsDtoCodeEnum.artistUnchanged: 'artist_unchanged',
  ProblemDetailsDtoCodeEnum.attachmentTooLarge: 'attachment_too_large',
  ProblemDetailsDtoCodeEnum.blacklistNoteRequired: 'blacklist_note_required',
  ProblemDetailsDtoCodeEnum.closureNotFound: 'closure_not_found',
  ProblemDetailsDtoCodeEnum.completionRequiresFinalPrice:
      'completion_requires_final_price',
  ProblemDetailsDtoCodeEnum.codeInvalid: 'code_invalid',
  ProblemDetailsDtoCodeEnum.codeRateLimited: 'code_rate_limited',
  ProblemDetailsDtoCodeEnum.consultationNotClosable:
      'consultation_not_closable',
  ProblemDetailsDtoCodeEnum.conversationNotFound: 'conversation_not_found',
  ProblemDetailsDtoCodeEnum.conversationBlocked: 'conversation_blocked',
  ProblemDetailsDtoCodeEnum.costMonthInFuture: 'cost_month_in_future',
  ProblemDetailsDtoCodeEnum.pauseInPast: 'pause_in_past',
  ProblemDetailsDtoCodeEnum.parkedQuestionNotFound: 'parked_question_not_found',
  ProblemDetailsDtoCodeEnum.parkedQuestionNotOpen: 'parked_question_not_open',
  ProblemDetailsDtoCodeEnum.parkedAnswerMessageInvalid:
      'parked_answer_message_invalid',
  ProblemDetailsDtoCodeEnum.simulationRunOpen: 'simulation_run_open',
  ProblemDetailsDtoCodeEnum.simulationRunRequired: 'simulation_run_required',
  ProblemDetailsDtoCodeEnum.botSettingsInvalid: 'bot_settings_invalid',
  ProblemDetailsDtoCodeEnum.botCardNotOpen: 'bot_card_not_open',
  ProblemDetailsDtoCodeEnum.botCardActionInvalid: 'bot_card_action_invalid',
  ProblemDetailsDtoCodeEnum.botDraftNotPending: 'bot_draft_not_pending',
  ProblemDetailsDtoCodeEnum.conversationWithoutPhone:
      'conversation_without_phone',
  ProblemDetailsDtoCodeEnum.customerNotFound: 'customer_not_found',
  ProblemDetailsDtoCodeEnum.customerOrPhoneRequired:
      'customer_or_phone_required',
  ProblemDetailsDtoCodeEnum.depositAmountRequired: 'deposit_amount_required',
  ProblemDetailsDtoCodeEnum.devToolsDisabled: 'dev_tools_disabled',
  ProblemDetailsDtoCodeEnum.deviceNotFound: 'device_not_found',
  ProblemDetailsDtoCodeEnum.emailTaken: 'email_taken',
  ProblemDetailsDtoCodeEnum.emptyMessage: 'empty_message',
  ProblemDetailsDtoCodeEnum.faqNotFound: 'faq_not_found',
  ProblemDetailsDtoCodeEnum.fileRequired: 'file_required',
  ProblemDetailsDtoCodeEnum.fileTooLarge: 'file_too_large',
  ProblemDetailsDtoCodeEnum.finalPriceRequired: 'final_price_required',
  ProblemDetailsDtoCodeEnum.forbidden: 'forbidden',
  ProblemDetailsDtoCodeEnum.oauthClientInvalid: 'oauth_client_invalid',
  ProblemDetailsDtoCodeEnum.mcpDisabled: 'mcp_disabled',
  ProblemDetailsDtoCodeEnum.googleHandoffInvalid: 'google_handoff_invalid',
  ProblemDetailsDtoCodeEnum.googleSigninNotConfigured:
      'google_signin_not_configured',
  ProblemDetailsDtoCodeEnum.googleNotConfigured: 'google_not_configured',
  ProblemDetailsDtoCodeEnum.hebcalUnavailable: 'hebcal_unavailable',
  ProblemDetailsDtoCodeEnum.holidayNotFound: 'holiday_not_found',
  ProblemDetailsDtoCodeEnum.invalidCursor: 'invalid_cursor',
  ProblemDetailsDtoCodeEnum.invalidPhone: 'invalid_phone',
  ProblemDetailsDtoCodeEnum.invalidWebhookSecret: 'invalid_webhook_secret',
  ProblemDetailsDtoCodeEnum.inviteAlreadyAccepted: 'invite_already_accepted',
  ProblemDetailsDtoCodeEnum.inviteExpired: 'invite_expired',
  ProblemDetailsDtoCodeEnum.inviteNotFound: 'invite_not_found',
  ProblemDetailsDtoCodeEnum.inviteNotPending: 'invite_not_pending',
  ProblemDetailsDtoCodeEnum.lastOwner: 'last_owner',
  ProblemDetailsDtoCodeEnum.mediaNotFound: 'media_not_found',
  ProblemDetailsDtoCodeEnum.messageNotFound: 'message_not_found',
  ProblemDetailsDtoCodeEnum.notificationNotFound: 'notification_not_found',
  ProblemDetailsDtoCodeEnum.onboardingIncomplete: 'onboarding_incomplete',
  ProblemDetailsDtoCodeEnum.setupStepRequired: 'setup_step_required',
  ProblemDetailsDtoCodeEnum.setupNotReady: 'setup_not_ready',
  ProblemDetailsDtoCodeEnum.phoneTaken: 'phone_taken',
  ProblemDetailsDtoCodeEnum.projectAlreadyCompleted:
      'project_already_completed',
  ProblemDetailsDtoCodeEnum.projectAlreadyLost: 'project_already_lost',
  ProblemDetailsDtoCodeEnum.projectAlreadyOpen: 'project_already_open',
  ProblemDetailsDtoCodeEnum.projectCustomerMismatch:
      'project_customer_mismatch',
  ProblemDetailsDtoCodeEnum.projectHasActiveAppointments:
      'project_has_active_appointments',
  ProblemDetailsDtoCodeEnum.projectIsLost: 'project_is_lost',
  ProblemDetailsDtoCodeEnum.projectNotFound: 'project_not_found',
  ProblemDetailsDtoCodeEnum.quoteRangeInvalid: 'quote_range_invalid',
  ProblemDetailsDtoCodeEnum.refreshTokenRequired: 'refresh_token_required',
  ProblemDetailsDtoCodeEnum.passkeysNotConfigured: 'passkeys_not_configured',
  ProblemDetailsDtoCodeEnum.passkeyChallengeInvalid:
      'passkey_challenge_invalid',
  ProblemDetailsDtoCodeEnum.passkeyInvalid: 'passkey_invalid',
  ProblemDetailsDtoCodeEnum.passkeyNotFound: 'passkey_not_found',
  ProblemDetailsDtoCodeEnum.refreshInvalid: 'refresh_invalid',
  ProblemDetailsDtoCodeEnum.sessionAlreadyClosed: 'session_already_closed',
  ProblemDetailsDtoCodeEnum.sessionCancelled: 'session_cancelled',
  ProblemDetailsDtoCodeEnum.staffInactive: 'staff_inactive',
  ProblemDetailsDtoCodeEnum.staffNotFound: 'staff_not_found',
  ProblemDetailsDtoCodeEnum.statusChangeNotAllowed: 'status_change_not_allowed',
  ProblemDetailsDtoCodeEnum.timeBlockNotFound: 'time_block_not_found',
  ProblemDetailsDtoCodeEnum.tokenInvalid: 'token_invalid',
  ProblemDetailsDtoCodeEnum.touchUpDaysRequired: 'touch_up_days_required',
  ProblemDetailsDtoCodeEnum.unauthorized: 'unauthorized',
  ProblemDetailsDtoCodeEnum.unsupportedImage: 'unsupported_image',
  ProblemDetailsDtoCodeEnum.templateNotFound: 'template_not_found',
  ProblemDetailsDtoCodeEnum.templateSubmitFailed: 'template_submit_failed',
  ProblemDetailsDtoCodeEnum.templateWordingInvalid: 'template_wording_invalid',
  ProblemDetailsDtoCodeEnum.templateWordingNotApproved:
      'template_wording_not_approved',
  ProblemDetailsDtoCodeEnum.templateWordingNotFound:
      'template_wording_not_found',
  ProblemDetailsDtoCodeEnum.templateWordingWaiting: 'template_wording_waiting',
  ProblemDetailsDtoCodeEnum.validationFailed: 'validation_failed',
  ProblemDetailsDtoCodeEnum.voiceNoteTooLarge: 'voice_note_too_large',
  ProblemDetailsDtoCodeEnum.voiceNoteUnreadable: 'voice_note_unreadable',
  ProblemDetailsDtoCodeEnum.waitlistEntryNotFound: 'waitlist_entry_not_found',
  ProblemDetailsDtoCodeEnum.waitlistEntryNotWaiting:
      'waitlist_entry_not_waiting',
  ProblemDetailsDtoCodeEnum.whatsappConnectionFailed:
      'whatsapp_connection_failed',
  ProblemDetailsDtoCodeEnum.whatsappNotConfigured: 'whatsapp_not_configured',
  ProblemDetailsDtoCodeEnum.whatsappSendFailed: 'whatsapp_send_failed',
  ProblemDetailsDtoCodeEnum.whatsappWindowClosed: 'whatsapp_window_closed',
  ProblemDetailsDtoCodeEnum.badRequest: 'bad_request',
  ProblemDetailsDtoCodeEnum.conflict: 'conflict',
  ProblemDetailsDtoCodeEnum.error: 'error',
  ProblemDetailsDtoCodeEnum.internalError: 'internal_error',
  ProblemDetailsDtoCodeEnum.notFound: 'not_found',
  ProblemDetailsDtoCodeEnum.rateLimited: 'rate_limited',
  ProblemDetailsDtoCodeEnum.unprocessable: 'unprocessable',
  ProblemDetailsDtoCodeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
