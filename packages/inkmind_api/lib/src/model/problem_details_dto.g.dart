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
  ProblemDetailsDtoCodeEnum.accountInactive: 'account_inactive',
  ProblemDetailsDtoCodeEnum.actionAlreadyHandled: 'action_already_handled',
  ProblemDetailsDtoCodeEnum.actionFailed: 'action_failed',
  ProblemDetailsDtoCodeEnum.actionNotFound: 'action_not_found',
  ProblemDetailsDtoCodeEnum.actionNotUndoable: 'action_not_undoable',
  ProblemDetailsDtoCodeEnum.aiConnectionFailed: 'ai_connection_failed',
  ProblemDetailsDtoCodeEnum.alreadyBootstrapped: 'already_bootstrapped',
  ProblemDetailsDtoCodeEnum.appointmentAlreadyConfirmed:
      'appointment_already_confirmed',
  ProblemDetailsDtoCodeEnum.appointmentNotFound: 'appointment_not_found',
  ProblemDetailsDtoCodeEnum.assistantConversationNotFound:
      'assistant_conversation_not_found',
  ProblemDetailsDtoCodeEnum.assistantModelFailed: 'assistant_model_failed',
  ProblemDetailsDtoCodeEnum.closureNotFound: 'closure_not_found',
  ProblemDetailsDtoCodeEnum.completionRequiresFinalPrice:
      'completion_requires_final_price',
  ProblemDetailsDtoCodeEnum.consultationNotClosable:
      'consultation_not_closable',
  ProblemDetailsDtoCodeEnum.conversationNotFound: 'conversation_not_found',
  ProblemDetailsDtoCodeEnum.conversationWithoutPhone:
      'conversation_without_phone',
  ProblemDetailsDtoCodeEnum.customerNotFound: 'customer_not_found',
  ProblemDetailsDtoCodeEnum.customerOrPhoneRequired:
      'customer_or_phone_required',
  ProblemDetailsDtoCodeEnum.depositAmountRequired: 'deposit_amount_required',
  ProblemDetailsDtoCodeEnum.deviceNotFound: 'device_not_found',
  ProblemDetailsDtoCodeEnum.emailTaken: 'email_taken',
  ProblemDetailsDtoCodeEnum.emptyMessage: 'empty_message',
  ProblemDetailsDtoCodeEnum.faqNotFound: 'faq_not_found',
  ProblemDetailsDtoCodeEnum.fileRequired: 'file_required',
  ProblemDetailsDtoCodeEnum.fileTooLarge: 'file_too_large',
  ProblemDetailsDtoCodeEnum.finalPriceRequired: 'final_price_required',
  ProblemDetailsDtoCodeEnum.forbidden: 'forbidden',
  ProblemDetailsDtoCodeEnum.googleNotConfigured: 'google_not_configured',
  ProblemDetailsDtoCodeEnum.healthDeclarationUrlMissing:
      'health_declaration_url_missing',
  ProblemDetailsDtoCodeEnum.hebcalUnavailable: 'hebcal_unavailable',
  ProblemDetailsDtoCodeEnum.invalidCredentials: 'invalid_credentials',
  ProblemDetailsDtoCodeEnum.invalidCursor: 'invalid_cursor',
  ProblemDetailsDtoCodeEnum.invalidPhone: 'invalid_phone',
  ProblemDetailsDtoCodeEnum.invalidStateTransition: 'invalid_state_transition',
  ProblemDetailsDtoCodeEnum.invalidWebhookSecret: 'invalid_webhook_secret',
  ProblemDetailsDtoCodeEnum.inviteAlreadyAccepted: 'invite_already_accepted',
  ProblemDetailsDtoCodeEnum.inviteExpired: 'invite_expired',
  ProblemDetailsDtoCodeEnum.inviteNotFound: 'invite_not_found',
  ProblemDetailsDtoCodeEnum.inviteNotPending: 'invite_not_pending',
  ProblemDetailsDtoCodeEnum.lastOwner: 'last_owner',
  ProblemDetailsDtoCodeEnum.mediaNotFound: 'media_not_found',
  ProblemDetailsDtoCodeEnum.messageNotFound: 'message_not_found',
  ProblemDetailsDtoCodeEnum.noActiveAppointment: 'no_active_appointment',
  ProblemDetailsDtoCodeEnum.notificationNotFound: 'notification_not_found',
  ProblemDetailsDtoCodeEnum.onboardingIncomplete: 'onboarding_incomplete',
  ProblemDetailsDtoCodeEnum.phoneTaken: 'phone_taken',
  ProblemDetailsDtoCodeEnum.priceRangeRequired: 'price_range_required',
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
  ProblemDetailsDtoCodeEnum.quoteSlotUnavailable: 'quote_slot_unavailable',
  ProblemDetailsDtoCodeEnum.refreshTokenRequired: 'refresh_token_required',
  ProblemDetailsDtoCodeEnum.refreshInvalid: 'refresh_invalid',
  ProblemDetailsDtoCodeEnum.resetTokenInvalid: 'reset_token_invalid',
  ProblemDetailsDtoCodeEnum.sessionAlreadyClosed: 'session_already_closed',
  ProblemDetailsDtoCodeEnum.sessionCancelled: 'session_cancelled',
  ProblemDetailsDtoCodeEnum.staffNotFound: 'staff_not_found',
  ProblemDetailsDtoCodeEnum.statusChangeNotAllowed: 'status_change_not_allowed',
  ProblemDetailsDtoCodeEnum.timeBlockNotFound: 'time_block_not_found',
  ProblemDetailsDtoCodeEnum.tokenInvalid: 'token_invalid',
  ProblemDetailsDtoCodeEnum.touchUpDaysRequired: 'touch_up_days_required',
  ProblemDetailsDtoCodeEnum.unauthorized: 'unauthorized',
  ProblemDetailsDtoCodeEnum.undoWindowClosed: 'undo_window_closed',
  ProblemDetailsDtoCodeEnum.unsupportedImage: 'unsupported_image',
  ProblemDetailsDtoCodeEnum.validationFailed: 'validation_failed',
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
