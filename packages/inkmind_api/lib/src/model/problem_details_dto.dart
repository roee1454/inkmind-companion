//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/problem_details_dto_errors_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'problem_details_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProblemDetailsDto {
  /// Returns a new [ProblemDetailsDto] instance.
  ProblemDetailsDto({

    required  this.type,

    required  this.title,

    required  this.status,

    required  this.code,

     this.detail,

    required  this.instance,

     this.errors,
  });

  @JsonKey(
    
    name: r'type',
    required: true,
    includeIfNull: false,
  )


  final String type;



  @JsonKey(
    
    name: r'title',
    required: true,
    includeIfNull: false,
  )


  final String title;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final int status;



  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProblemDetailsDtoCodeEnum.unknownDefaultOpenApi,
  )


  final ProblemDetailsDtoCodeEnum code;



  @JsonKey(
    
    name: r'detail',
    required: false,
    includeIfNull: false,
  )


  final String? detail;



  @JsonKey(
    
    name: r'instance',
    required: true,
    includeIfNull: false,
  )


  final String instance;



  @JsonKey(
    
    name: r'errors',
    required: false,
    includeIfNull: false,
  )


  final List<ProblemDetailsDtoErrorsInner>? errors;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProblemDetailsDto &&
      other.type == type &&
      other.title == title &&
      other.status == status &&
      other.code == code &&
      other.detail == detail &&
      other.instance == instance &&
      other.errors == errors;

    @override
    int get hashCode =>
        type.hashCode +
        title.hashCode +
        status.hashCode +
        code.hashCode +
        detail.hashCode +
        instance.hashCode +
        errors.hashCode;

  factory ProblemDetailsDto.fromJson(Map<String, dynamic> json) => _$ProblemDetailsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ProblemDetailsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ProblemDetailsDtoCodeEnum {
@JsonValue(r'access_token_not_found')
accessTokenNotFound(r'access_token_not_found'),
@JsonValue(r'account_inactive')
accountInactive(r'account_inactive'),
@JsonValue(r'appointment_not_found')
appointmentNotFound(r'appointment_not_found'),
@JsonValue(r'artist_not_available')
artistNotAvailable(r'artist_not_available'),
@JsonValue(r'artist_unchanged')
artistUnchanged(r'artist_unchanged'),
@JsonValue(r'attachment_too_large')
attachmentTooLarge(r'attachment_too_large'),
@JsonValue(r'blacklist_note_required')
blacklistNoteRequired(r'blacklist_note_required'),
@JsonValue(r'closure_not_found')
closureNotFound(r'closure_not_found'),
@JsonValue(r'completion_requires_final_price')
completionRequiresFinalPrice(r'completion_requires_final_price'),
@JsonValue(r'code_invalid')
codeInvalid(r'code_invalid'),
@JsonValue(r'code_rate_limited')
codeRateLimited(r'code_rate_limited'),
@JsonValue(r'consultation_not_closable')
consultationNotClosable(r'consultation_not_closable'),
@JsonValue(r'conversation_not_found')
conversationNotFound(r'conversation_not_found'),
@JsonValue(r'conversation_blocked')
conversationBlocked(r'conversation_blocked'),
@JsonValue(r'cost_month_in_future')
costMonthInFuture(r'cost_month_in_future'),
@JsonValue(r'pause_in_past')
pauseInPast(r'pause_in_past'),
@JsonValue(r'parked_question_not_found')
parkedQuestionNotFound(r'parked_question_not_found'),
@JsonValue(r'parked_question_not_open')
parkedQuestionNotOpen(r'parked_question_not_open'),
@JsonValue(r'parked_answer_message_invalid')
parkedAnswerMessageInvalid(r'parked_answer_message_invalid'),
@JsonValue(r'simulation_run_open')
simulationRunOpen(r'simulation_run_open'),
@JsonValue(r'simulation_run_required')
simulationRunRequired(r'simulation_run_required'),
@JsonValue(r'bot_settings_invalid')
botSettingsInvalid(r'bot_settings_invalid'),
@JsonValue(r'bot_card_not_open')
botCardNotOpen(r'bot_card_not_open'),
@JsonValue(r'bot_card_action_invalid')
botCardActionInvalid(r'bot_card_action_invalid'),
@JsonValue(r'bot_draft_not_pending')
botDraftNotPending(r'bot_draft_not_pending'),
@JsonValue(r'conversation_without_phone')
conversationWithoutPhone(r'conversation_without_phone'),
@JsonValue(r'customer_not_found')
customerNotFound(r'customer_not_found'),
@JsonValue(r'customer_or_phone_required')
customerOrPhoneRequired(r'customer_or_phone_required'),
@JsonValue(r'deposit_amount_required')
depositAmountRequired(r'deposit_amount_required'),
@JsonValue(r'dev_tools_disabled')
devToolsDisabled(r'dev_tools_disabled'),
@JsonValue(r'device_not_found')
deviceNotFound(r'device_not_found'),
@JsonValue(r'email_taken')
emailTaken(r'email_taken'),
@JsonValue(r'empty_message')
emptyMessage(r'empty_message'),
@JsonValue(r'faq_not_found')
faqNotFound(r'faq_not_found'),
@JsonValue(r'file_required')
fileRequired(r'file_required'),
@JsonValue(r'file_too_large')
fileTooLarge(r'file_too_large'),
@JsonValue(r'final_price_required')
finalPriceRequired(r'final_price_required'),
@JsonValue(r'forbidden')
forbidden(r'forbidden'),
@JsonValue(r'oauth_client_invalid')
oauthClientInvalid(r'oauth_client_invalid'),
@JsonValue(r'mcp_disabled')
mcpDisabled(r'mcp_disabled'),
@JsonValue(r'google_handoff_invalid')
googleHandoffInvalid(r'google_handoff_invalid'),
@JsonValue(r'google_signin_not_configured')
googleSigninNotConfigured(r'google_signin_not_configured'),
@JsonValue(r'google_not_configured')
googleNotConfigured(r'google_not_configured'),
@JsonValue(r'hebcal_unavailable')
hebcalUnavailable(r'hebcal_unavailable'),
@JsonValue(r'holiday_not_found')
holidayNotFound(r'holiday_not_found'),
@JsonValue(r'invalid_cursor')
invalidCursor(r'invalid_cursor'),
@JsonValue(r'invalid_phone')
invalidPhone(r'invalid_phone'),
@JsonValue(r'invalid_webhook_secret')
invalidWebhookSecret(r'invalid_webhook_secret'),
@JsonValue(r'invite_already_accepted')
inviteAlreadyAccepted(r'invite_already_accepted'),
@JsonValue(r'invite_expired')
inviteExpired(r'invite_expired'),
@JsonValue(r'invite_not_found')
inviteNotFound(r'invite_not_found'),
@JsonValue(r'invite_not_pending')
inviteNotPending(r'invite_not_pending'),
@JsonValue(r'last_owner')
lastOwner(r'last_owner'),
@JsonValue(r'media_not_found')
mediaNotFound(r'media_not_found'),
@JsonValue(r'message_not_found')
messageNotFound(r'message_not_found'),
@JsonValue(r'notification_not_found')
notificationNotFound(r'notification_not_found'),
@JsonValue(r'onboarding_incomplete')
onboardingIncomplete(r'onboarding_incomplete'),
@JsonValue(r'setup_step_required')
setupStepRequired(r'setup_step_required'),
@JsonValue(r'setup_not_ready')
setupNotReady(r'setup_not_ready'),
@JsonValue(r'phone_taken')
phoneTaken(r'phone_taken'),
@JsonValue(r'project_already_completed')
projectAlreadyCompleted(r'project_already_completed'),
@JsonValue(r'project_already_lost')
projectAlreadyLost(r'project_already_lost'),
@JsonValue(r'project_already_open')
projectAlreadyOpen(r'project_already_open'),
@JsonValue(r'project_customer_mismatch')
projectCustomerMismatch(r'project_customer_mismatch'),
@JsonValue(r'project_has_active_appointments')
projectHasActiveAppointments(r'project_has_active_appointments'),
@JsonValue(r'project_is_lost')
projectIsLost(r'project_is_lost'),
@JsonValue(r'project_not_found')
projectNotFound(r'project_not_found'),
@JsonValue(r'quote_range_invalid')
quoteRangeInvalid(r'quote_range_invalid'),
@JsonValue(r'refresh_token_required')
refreshTokenRequired(r'refresh_token_required'),
@JsonValue(r'passkeys_not_configured')
passkeysNotConfigured(r'passkeys_not_configured'),
@JsonValue(r'passkey_challenge_invalid')
passkeyChallengeInvalid(r'passkey_challenge_invalid'),
@JsonValue(r'passkey_invalid')
passkeyInvalid(r'passkey_invalid'),
@JsonValue(r'passkey_not_found')
passkeyNotFound(r'passkey_not_found'),
@JsonValue(r'refresh_invalid')
refreshInvalid(r'refresh_invalid'),
@JsonValue(r'session_already_closed')
sessionAlreadyClosed(r'session_already_closed'),
@JsonValue(r'session_cancelled')
sessionCancelled(r'session_cancelled'),
@JsonValue(r'staff_inactive')
staffInactive(r'staff_inactive'),
@JsonValue(r'staff_not_found')
staffNotFound(r'staff_not_found'),
@JsonValue(r'status_change_not_allowed')
statusChangeNotAllowed(r'status_change_not_allowed'),
@JsonValue(r'time_block_not_found')
timeBlockNotFound(r'time_block_not_found'),
@JsonValue(r'token_invalid')
tokenInvalid(r'token_invalid'),
@JsonValue(r'touch_up_days_required')
touchUpDaysRequired(r'touch_up_days_required'),
@JsonValue(r'unauthorized')
unauthorized(r'unauthorized'),
@JsonValue(r'unsupported_image')
unsupportedImage(r'unsupported_image'),
@JsonValue(r'template_not_found')
templateNotFound(r'template_not_found'),
@JsonValue(r'template_submit_failed')
templateSubmitFailed(r'template_submit_failed'),
@JsonValue(r'template_wording_invalid')
templateWordingInvalid(r'template_wording_invalid'),
@JsonValue(r'template_wording_not_approved')
templateWordingNotApproved(r'template_wording_not_approved'),
@JsonValue(r'template_wording_not_found')
templateWordingNotFound(r'template_wording_not_found'),
@JsonValue(r'template_wording_waiting')
templateWordingWaiting(r'template_wording_waiting'),
@JsonValue(r'validation_failed')
validationFailed(r'validation_failed'),
@JsonValue(r'voice_note_too_large')
voiceNoteTooLarge(r'voice_note_too_large'),
@JsonValue(r'voice_note_unreadable')
voiceNoteUnreadable(r'voice_note_unreadable'),
@JsonValue(r'waitlist_entry_not_found')
waitlistEntryNotFound(r'waitlist_entry_not_found'),
@JsonValue(r'waitlist_entry_not_waiting')
waitlistEntryNotWaiting(r'waitlist_entry_not_waiting'),
@JsonValue(r'whatsapp_connection_failed')
whatsappConnectionFailed(r'whatsapp_connection_failed'),
@JsonValue(r'whatsapp_not_configured')
whatsappNotConfigured(r'whatsapp_not_configured'),
@JsonValue(r'whatsapp_send_failed')
whatsappSendFailed(r'whatsapp_send_failed'),
@JsonValue(r'whatsapp_window_closed')
whatsappWindowClosed(r'whatsapp_window_closed'),
@JsonValue(r'bad_request')
badRequest(r'bad_request'),
@JsonValue(r'conflict')
conflict(r'conflict'),
@JsonValue(r'error')
error(r'error'),
@JsonValue(r'internal_error')
internalError(r'internal_error'),
@JsonValue(r'not_found')
notFound(r'not_found'),
@JsonValue(r'rate_limited')
rateLimited(r'rate_limited'),
@JsonValue(r'unprocessable')
unprocessable(r'unprocessable'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ProblemDetailsDtoCodeEnum(this.value);

final String value;

@override
String toString() => value;
}


