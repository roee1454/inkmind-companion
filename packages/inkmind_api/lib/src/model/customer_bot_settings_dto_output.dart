//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/customer_bot_settings_dto_output_bot_texts.dart';
import 'package:inkmind_api/src/model/customer_bot_settings_dto_output_bot_active_hours_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_bot_settings_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerBotSettingsDtoOutput {
  /// Returns a new [CustomerBotSettingsDtoOutput] instance.
  CustomerBotSettingsDtoOutput({

    required  this.botLevel,

    required  this.botScheduleMode,

    required  this.botActiveHours,

    required  this.staffApprovalBeforeHold,

    required  this.bookingHorizonDays,

    required  this.holdHours,

    required  this.holdReminderHours,

    required  this.requestNudgeHours,

    required  this.requestAbandonHours,

    required  this.waitlistOfferMinutes,

    required  this.waitlistExpiryDays,

    required  this.staffIdleReminderHours,

    required  this.proofReviewReminderHours,

    required  this.parkUnknownQuestions,

    required  this.parkedQuestionReminderHours,

    required  this.parkedQuestionEscalateHours,

    required  this.depositConsultation,

    required  this.depositSession,

    required  this.depositTouchUp,

    required  this.botContext,

    required  this.botTexts,
  });

  @JsonKey(
    
    name: r'botLevel',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerBotSettingsDtoOutputBotLevelEnum.unknownDefaultOpenApi,
  )


  final CustomerBotSettingsDtoOutputBotLevelEnum botLevel;



  @JsonKey(
    
    name: r'botScheduleMode',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerBotSettingsDtoOutputBotScheduleModeEnum.unknownDefaultOpenApi,
  )


  final CustomerBotSettingsDtoOutputBotScheduleModeEnum botScheduleMode;



  @JsonKey(
    
    name: r'botActiveHours',
    required: true,
    includeIfNull: false,
  )


  final List<CustomerBotSettingsDtoOutputBotActiveHoursInner> botActiveHours;



  @JsonKey(
    
    name: r'staffApprovalBeforeHold',
    required: true,
    includeIfNull: false,
  )


  final bool staffApprovalBeforeHold;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'bookingHorizonDays',
    required: true,
    includeIfNull: false,
  )


  final int bookingHorizonDays;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'holdHours',
    required: true,
    includeIfNull: false,
  )


  final int holdHours;



  @JsonKey(
    
    name: r'holdReminderHours',
    required: true,
    includeIfNull: false,
  )


  final List<int> holdReminderHours;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'requestNudgeHours',
    required: true,
    includeIfNull: false,
  )


  final int requestNudgeHours;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'requestAbandonHours',
    required: true,
    includeIfNull: false,
  )


  final int requestAbandonHours;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'waitlistOfferMinutes',
    required: true,
    includeIfNull: false,
  )


  final int waitlistOfferMinutes;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'waitlistExpiryDays',
    required: true,
    includeIfNull: false,
  )


  final int waitlistExpiryDays;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'staffIdleReminderHours',
    required: true,
    includeIfNull: false,
  )


  final int staffIdleReminderHours;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'proofReviewReminderHours',
    required: true,
    includeIfNull: false,
  )


  final int proofReviewReminderHours;



  @JsonKey(
    
    name: r'parkUnknownQuestions',
    required: true,
    includeIfNull: false,
  )


  final bool parkUnknownQuestions;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'parkedQuestionReminderHours',
    required: true,
    includeIfNull: false,
  )


  final int parkedQuestionReminderHours;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'parkedQuestionEscalateHours',
    required: true,
    includeIfNull: false,
  )


  final int parkedQuestionEscalateHours;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'depositConsultation',
    required: true,
    includeIfNull: true,
  )


  final int? depositConsultation;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'depositSession',
    required: true,
    includeIfNull: true,
  )


  final int? depositSession;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'depositTouchUp',
    required: true,
    includeIfNull: true,
  )


  final int? depositTouchUp;



  @JsonKey(
    
    name: r'botContext',
    required: true,
    includeIfNull: false,
  )


  final String botContext;



  @JsonKey(
    
    name: r'botTexts',
    required: true,
    includeIfNull: false,
  )


  final CustomerBotSettingsDtoOutputBotTexts botTexts;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerBotSettingsDtoOutput &&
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

  factory CustomerBotSettingsDtoOutput.fromJson(Map<String, dynamic> json) => _$CustomerBotSettingsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerBotSettingsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CustomerBotSettingsDtoOutputBotLevelEnum {
@JsonValue(r'off')
off(r'off'),
@JsonValue(r'supervised')
supervised(r'supervised'),
@JsonValue(r'free')
free(r'free'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CustomerBotSettingsDtoOutputBotLevelEnum(this.value);

final String value;

@override
String toString() => value;
}



enum CustomerBotSettingsDtoOutputBotScheduleModeEnum {
@JsonValue(r'always_on')
alwaysOn(r'always_on'),
@JsonValue(r'custom_hours')
customHours(r'custom_hours'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CustomerBotSettingsDtoOutputBotScheduleModeEnum(this.value);

final String value;

@override
String toString() => value;
}


