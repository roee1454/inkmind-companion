// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_customer_bot_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateCustomerBotSettingsDto _$UpdateCustomerBotSettingsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateCustomerBotSettingsDto', json, ($checkedConvert) {
  final val = UpdateCustomerBotSettingsDto(
    botLevel: $checkedConvert(
      'botLevel',
      (v) => $enumDecodeNullable(
        _$UpdateCustomerBotSettingsDtoBotLevelEnumEnumMap,
        v,
        unknownValue:
            UpdateCustomerBotSettingsDtoBotLevelEnum.unknownDefaultOpenApi,
      ),
    ),
    botScheduleMode: $checkedConvert(
      'botScheduleMode',
      (v) => $enumDecodeNullable(
        _$UpdateCustomerBotSettingsDtoBotScheduleModeEnumEnumMap,
        v,
        unknownValue: UpdateCustomerBotSettingsDtoBotScheduleModeEnum
            .unknownDefaultOpenApi,
      ),
    ),
    botActiveHours: $checkedConvert(
      'botActiveHours',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => UpdateCustomerBotSettingsDtoBotActiveHoursInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    staffApprovalBeforeHold: $checkedConvert(
      'staffApprovalBeforeHold',
      (v) => v as bool?,
    ),
    bookingHorizonDays: $checkedConvert(
      'bookingHorizonDays',
      (v) => (v as num?)?.toInt(),
    ),
    holdHours: $checkedConvert('holdHours', (v) => (v as num?)?.toInt()),
    holdReminderHours: $checkedConvert(
      'holdReminderHours',
      (v) => (v as List<dynamic>?)?.map((e) => (e as num).toInt()).toList(),
    ),
    requestNudgeHours: $checkedConvert(
      'requestNudgeHours',
      (v) => (v as num?)?.toInt(),
    ),
    requestAbandonHours: $checkedConvert(
      'requestAbandonHours',
      (v) => (v as num?)?.toInt(),
    ),
    waitlistOfferMinutes: $checkedConvert(
      'waitlistOfferMinutes',
      (v) => (v as num?)?.toInt(),
    ),
    waitlistExpiryDays: $checkedConvert(
      'waitlistExpiryDays',
      (v) => (v as num?)?.toInt(),
    ),
    staffIdleReminderHours: $checkedConvert(
      'staffIdleReminderHours',
      (v) => (v as num?)?.toInt(),
    ),
    proofReviewReminderHours: $checkedConvert(
      'proofReviewReminderHours',
      (v) => (v as num?)?.toInt(),
    ),
    parkUnknownQuestions: $checkedConvert(
      'parkUnknownQuestions',
      (v) => v as bool?,
    ),
    parkedQuestionReminderHours: $checkedConvert(
      'parkedQuestionReminderHours',
      (v) => (v as num?)?.toInt(),
    ),
    parkedQuestionEscalateHours: $checkedConvert(
      'parkedQuestionEscalateHours',
      (v) => (v as num?)?.toInt(),
    ),
    depositConsultation: $checkedConvert(
      'depositConsultation',
      (v) => (v as num?)?.toInt(),
    ),
    depositSession: $checkedConvert(
      'depositSession',
      (v) => (v as num?)?.toInt(),
    ),
    depositTouchUp: $checkedConvert(
      'depositTouchUp',
      (v) => (v as num?)?.toInt(),
    ),
    botContext: $checkedConvert('botContext', (v) => v as String?),
    botTexts: $checkedConvert(
      'botTexts',
      (v) => v == null
          ? null
          : UpdateCustomerBotSettingsDtoBotTexts.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$UpdateCustomerBotSettingsDtoToJson(
  UpdateCustomerBotSettingsDto instance,
) => <String, dynamic>{
  'botLevel':
      ?_$UpdateCustomerBotSettingsDtoBotLevelEnumEnumMap[instance.botLevel],
  'botScheduleMode':
      ?_$UpdateCustomerBotSettingsDtoBotScheduleModeEnumEnumMap[instance
          .botScheduleMode],
  'botActiveHours': ?instance.botActiveHours?.map((e) => e.toJson()).toList(),
  'staffApprovalBeforeHold': ?instance.staffApprovalBeforeHold,
  'bookingHorizonDays': ?instance.bookingHorizonDays,
  'holdHours': ?instance.holdHours,
  'holdReminderHours': ?instance.holdReminderHours,
  'requestNudgeHours': ?instance.requestNudgeHours,
  'requestAbandonHours': ?instance.requestAbandonHours,
  'waitlistOfferMinutes': ?instance.waitlistOfferMinutes,
  'waitlistExpiryDays': ?instance.waitlistExpiryDays,
  'staffIdleReminderHours': ?instance.staffIdleReminderHours,
  'proofReviewReminderHours': ?instance.proofReviewReminderHours,
  'parkUnknownQuestions': ?instance.parkUnknownQuestions,
  'parkedQuestionReminderHours': ?instance.parkedQuestionReminderHours,
  'parkedQuestionEscalateHours': ?instance.parkedQuestionEscalateHours,
  'depositConsultation': ?instance.depositConsultation,
  'depositSession': ?instance.depositSession,
  'depositTouchUp': ?instance.depositTouchUp,
  'botContext': ?instance.botContext,
  'botTexts': ?instance.botTexts?.toJson(),
};

const _$UpdateCustomerBotSettingsDtoBotLevelEnumEnumMap = {
  UpdateCustomerBotSettingsDtoBotLevelEnum.off: 'off',
  UpdateCustomerBotSettingsDtoBotLevelEnum.supervised: 'supervised',
  UpdateCustomerBotSettingsDtoBotLevelEnum.free: 'free',
  UpdateCustomerBotSettingsDtoBotLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$UpdateCustomerBotSettingsDtoBotScheduleModeEnumEnumMap = {
  UpdateCustomerBotSettingsDtoBotScheduleModeEnum.alwaysOn: 'always_on',
  UpdateCustomerBotSettingsDtoBotScheduleModeEnum.customHours: 'custom_hours',
  UpdateCustomerBotSettingsDtoBotScheduleModeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
