//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/update_customer_bot_settings_dto_bot_texts.dart';
import 'package:inkmind_api/src/model/update_customer_bot_settings_dto_bot_active_hours_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_customer_bot_settings_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateCustomerBotSettingsDto {
  /// Returns a new [UpdateCustomerBotSettingsDto] instance.
  UpdateCustomerBotSettingsDto({

     this.botLevel,

     this.botScheduleMode,

     this.botActiveHours,

     this.staffApprovalBeforeHold,

     this.bookingHorizonDays,

     this.holdHours,

     this.holdReminderHours,

     this.requestNudgeHours,

     this.requestAbandonHours,

     this.waitlistOfferMinutes,

     this.waitlistExpiryDays,

     this.staffIdleReminderHours,

     this.proofReviewReminderHours,

     this.parkUnknownQuestions,

     this.parkedQuestionReminderHours,

     this.parkedQuestionEscalateHours,

     this.depositConsultation,

     this.depositSession,

     this.depositTouchUp,

     this.botContext,

     this.botTexts,
  });

  @JsonKey(
    
    name: r'botLevel',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateCustomerBotSettingsDtoBotLevelEnum.unknownDefaultOpenApi,
  )


  final UpdateCustomerBotSettingsDtoBotLevelEnum? botLevel;



  @JsonKey(
    
    name: r'botScheduleMode',
    required: false,
    includeIfNull: false,
  unknownEnumValue: UpdateCustomerBotSettingsDtoBotScheduleModeEnum.unknownDefaultOpenApi,
  )


  final UpdateCustomerBotSettingsDtoBotScheduleModeEnum? botScheduleMode;



  @JsonKey(
    
    name: r'botActiveHours',
    required: false,
    includeIfNull: false,
  )


  final List<UpdateCustomerBotSettingsDtoBotActiveHoursInner>? botActiveHours;



  @JsonKey(
    
    name: r'staffApprovalBeforeHold',
    required: false,
    includeIfNull: false,
  )


  final bool? staffApprovalBeforeHold;



          // minimum: 1
          // maximum: 730
  @JsonKey(
    
    name: r'bookingHorizonDays',
    required: false,
    includeIfNull: false,
  )


  final int? bookingHorizonDays;



          // minimum: 1
          // maximum: 336
  @JsonKey(
    
    name: r'holdHours',
    required: false,
    includeIfNull: false,
  )


  final int? holdHours;



  @JsonKey(
    
    name: r'holdReminderHours',
    required: false,
    includeIfNull: false,
  )


  final List<int>? holdReminderHours;



          // minimum: 1
          // maximum: 336
  @JsonKey(
    
    name: r'requestNudgeHours',
    required: false,
    includeIfNull: false,
  )


  final int? requestNudgeHours;



          // minimum: 1
          // maximum: 1440
  @JsonKey(
    
    name: r'requestAbandonHours',
    required: false,
    includeIfNull: false,
  )


  final int? requestAbandonHours;



          // minimum: 5
          // maximum: 1440
  @JsonKey(
    
    name: r'waitlistOfferMinutes',
    required: false,
    includeIfNull: false,
  )


  final int? waitlistOfferMinutes;



          // minimum: 1
          // maximum: 365
  @JsonKey(
    
    name: r'waitlistExpiryDays',
    required: false,
    includeIfNull: false,
  )


  final int? waitlistExpiryDays;



          // minimum: 1
          // maximum: 72
  @JsonKey(
    
    name: r'staffIdleReminderHours',
    required: false,
    includeIfNull: false,
  )


  final int? staffIdleReminderHours;



          // minimum: 1
          // maximum: 72
  @JsonKey(
    
    name: r'proofReviewReminderHours',
    required: false,
    includeIfNull: false,
  )


  final int? proofReviewReminderHours;



  @JsonKey(
    
    name: r'parkUnknownQuestions',
    required: false,
    includeIfNull: false,
  )


  final bool? parkUnknownQuestions;



          // minimum: 1
          // maximum: 72
  @JsonKey(
    
    name: r'parkedQuestionReminderHours',
    required: false,
    includeIfNull: false,
  )


  final int? parkedQuestionReminderHours;



          // minimum: 1
          // maximum: 168
  @JsonKey(
    
    name: r'parkedQuestionEscalateHours',
    required: false,
    includeIfNull: false,
  )


  final int? parkedQuestionEscalateHours;



          // minimum: 1
          // maximum: 100000
  @JsonKey(
    
    name: r'depositConsultation',
    required: false,
    includeIfNull: false,
  )


  final int? depositConsultation;



          // minimum: 1
          // maximum: 100000
  @JsonKey(
    
    name: r'depositSession',
    required: false,
    includeIfNull: false,
  )


  final int? depositSession;



          // minimum: 1
          // maximum: 100000
  @JsonKey(
    
    name: r'depositTouchUp',
    required: false,
    includeIfNull: false,
  )


  final int? depositTouchUp;



  @JsonKey(
    
    name: r'botContext',
    required: false,
    includeIfNull: false,
  )


  final String? botContext;



  @JsonKey(
    
    name: r'botTexts',
    required: false,
    includeIfNull: false,
  )


  final UpdateCustomerBotSettingsDtoBotTexts? botTexts;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UpdateCustomerBotSettingsDto &&
      other.botLevel == botLevel &&
      other.botScheduleMode == botScheduleMode &&
      other.botActiveHours == botActiveHours &&
      other.staffApprovalBeforeHold == staffApprovalBeforeHold &&
      other.bookingHorizonDays == bookingHorizonDays &&
      other.holdHours == holdHours &&
      other.holdReminderHours == holdReminderHours &&
      other.requestNudgeHours == requestNudgeHours &&
      other.requestAbandonHours == requestAbandonHours &&
      other.waitlistOfferMinutes == waitlistOfferMinutes &&
      other.waitlistExpiryDays == waitlistExpiryDays &&
      other.staffIdleReminderHours == staffIdleReminderHours &&
      other.proofReviewReminderHours == proofReviewReminderHours &&
      other.parkUnknownQuestions == parkUnknownQuestions &&
      other.parkedQuestionReminderHours == parkedQuestionReminderHours &&
      other.parkedQuestionEscalateHours == parkedQuestionEscalateHours &&
      other.depositConsultation == depositConsultation &&
      other.depositSession == depositSession &&
      other.depositTouchUp == depositTouchUp &&
      other.botContext == botContext &&
      other.botTexts == botTexts;

    @override
    int get hashCode =>
        botLevel.hashCode +
        botScheduleMode.hashCode +
        botActiveHours.hashCode +
        staffApprovalBeforeHold.hashCode +
        bookingHorizonDays.hashCode +
        holdHours.hashCode +
        holdReminderHours.hashCode +
        requestNudgeHours.hashCode +
        requestAbandonHours.hashCode +
        waitlistOfferMinutes.hashCode +
        waitlistExpiryDays.hashCode +
        staffIdleReminderHours.hashCode +
        proofReviewReminderHours.hashCode +
        parkUnknownQuestions.hashCode +
        parkedQuestionReminderHours.hashCode +
        parkedQuestionEscalateHours.hashCode +
        (depositConsultation == null ? 0 : depositConsultation.hashCode) +
        (depositSession == null ? 0 : depositSession.hashCode) +
        (depositTouchUp == null ? 0 : depositTouchUp.hashCode) +
        botContext.hashCode +
        botTexts.hashCode;

  factory UpdateCustomerBotSettingsDto.fromJson(Map<String, dynamic> json) => _$UpdateCustomerBotSettingsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateCustomerBotSettingsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum UpdateCustomerBotSettingsDtoBotLevelEnum {
@JsonValue(r'off')
off(r'off'),
@JsonValue(r'supervised')
supervised(r'supervised'),
@JsonValue(r'free')
free(r'free'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateCustomerBotSettingsDtoBotLevelEnum(this.value);

final String value;

@override
String toString() => value;
}



enum UpdateCustomerBotSettingsDtoBotScheduleModeEnum {
@JsonValue(r'always_on')
alwaysOn(r'always_on'),
@JsonValue(r'custom_hours')
customHours(r'custom_hours'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UpdateCustomerBotSettingsDtoBotScheduleModeEnum(this.value);

final String value;

@override
String toString() => value;
}


