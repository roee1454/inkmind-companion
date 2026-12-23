// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_bot_settings_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerBotSettingsDtoOutput _$CustomerBotSettingsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerBotSettingsDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'botLevel',
      'botScheduleMode',
      'botActiveHours',
      'staffApprovalBeforeHold',
      'bookingHorizonDays',
      'holdHours',
      'holdReminderHours',
      'requestNudgeHours',
      'requestAbandonHours',
      'waitlistOfferMinutes',
      'waitlistExpiryDays',
      'staffIdleReminderHours',
      'proofReviewReminderHours',
      'parkUnknownQuestions',
      'parkedQuestionReminderHours',
      'parkedQuestionEscalateHours',
      'depositConsultation',
      'depositSession',
      'depositTouchUp',
      'botContext',
      'botTexts',
    ],
  );
  final val = CustomerBotSettingsDtoOutput(
    botLevel: $checkedConvert(
      'botLevel',
      (v) => $enumDecode(
        _$CustomerBotSettingsDtoOutputBotLevelEnumEnumMap,
        v,
        unknownValue:
            CustomerBotSettingsDtoOutputBotLevelEnum.unknownDefaultOpenApi,
      ),
    ),
    botScheduleMode: $checkedConvert(
      'botScheduleMode',
      (v) => $enumDecode(
        _$CustomerBotSettingsDtoOutputBotScheduleModeEnumEnumMap,
        v,
        unknownValue: CustomerBotSettingsDtoOutputBotScheduleModeEnum
            .unknownDefaultOpenApi,
      ),
    ),
    botActiveHours: $checkedConvert(
      'botActiveHours',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CustomerBotSettingsDtoOutputBotActiveHoursInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    staffApprovalBeforeHold: $checkedConvert(
      'staffApprovalBeforeHold',
      (v) => v as bool,
    ),
    bookingHorizonDays: $checkedConvert(
      'bookingHorizonDays',
      (v) => (v as num).toInt(),
    ),
    holdHours: $checkedConvert('holdHours', (v) => (v as num).toInt()),
    holdReminderHours: $checkedConvert(
      'holdReminderHours',
      (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
    ),
    requestNudgeHours: $checkedConvert(
      'requestNudgeHours',
      (v) => (v as num).toInt(),
    ),
    requestAbandonHours: $checkedConvert(
      'requestAbandonHours',
      (v) => (v as num).toInt(),
    ),
    waitlistOfferMinutes: $checkedConvert(
      'waitlistOfferMinutes',
      (v) => (v as num).toInt(),
    ),
    waitlistExpiryDays: $checkedConvert(
      'waitlistExpiryDays',
      (v) => (v as num).toInt(),
    ),
    staffIdleReminderHours: $checkedConvert(
      'staffIdleReminderHours',
      (v) => (v as num).toInt(),
    ),
    proofReviewReminderHours: $checkedConvert(
      'proofReviewReminderHours',
      (v) => (v as num).toInt(),
    ),
    parkUnknownQuestions: $checkedConvert(
      'parkUnknownQuestions',
      (v) => v as bool,
    ),
    parkedQuestionReminderHours: $checkedConvert(
      'parkedQuestionReminderHours',
      (v) => (v as num).toInt(),
    ),
    parkedQuestionEscalateHours: $checkedConvert(
      'parkedQuestionEscalateHours',
      (v) => (v as num).toInt(),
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
    botContext: $checkedConvert('botContext', (v) => v as String),
    botTexts: $checkedConvert(
      'botTexts',
      (v) => CustomerBotSettingsDtoOutputBotTexts.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerBotSettingsDtoOutputToJson(
  CustomerBotSettingsDtoOutput instance,
) => <String, dynamic>{
  'botLevel':
      _$CustomerBotSettingsDtoOutputBotLevelEnumEnumMap[instance.botLevel]!,
  'botScheduleMode':
      _$CustomerBotSettingsDtoOutputBotScheduleModeEnumEnumMap[instance
          .botScheduleMode]!,
  'botActiveHours': instance.botActiveHours.map((e) => e.toJson()).toList(),
  'staffApprovalBeforeHold': instance.staffApprovalBeforeHold,
  'bookingHorizonDays': instance.bookingHorizonDays,
  'holdHours': instance.holdHours,
  'holdReminderHours': instance.holdReminderHours,
  'requestNudgeHours': instance.requestNudgeHours,
  'requestAbandonHours': instance.requestAbandonHours,
  'waitlistOfferMinutes': instance.waitlistOfferMinutes,
  'waitlistExpiryDays': instance.waitlistExpiryDays,
  'staffIdleReminderHours': instance.staffIdleReminderHours,
  'proofReviewReminderHours': instance.proofReviewReminderHours,
  'parkUnknownQuestions': instance.parkUnknownQuestions,
  'parkedQuestionReminderHours': instance.parkedQuestionReminderHours,
  'parkedQuestionEscalateHours': instance.parkedQuestionEscalateHours,
  'depositConsultation': instance.depositConsultation,
  'depositSession': instance.depositSession,
  'depositTouchUp': instance.depositTouchUp,
  'botContext': instance.botContext,
  'botTexts': instance.botTexts.toJson(),
};

const _$CustomerBotSettingsDtoOutputBotLevelEnumEnumMap = {
  CustomerBotSettingsDtoOutputBotLevelEnum.off: 'off',
  CustomerBotSettingsDtoOutputBotLevelEnum.supervised: 'supervised',
  CustomerBotSettingsDtoOutputBotLevelEnum.free: 'free',
  CustomerBotSettingsDtoOutputBotLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CustomerBotSettingsDtoOutputBotScheduleModeEnumEnumMap = {
  CustomerBotSettingsDtoOutputBotScheduleModeEnum.alwaysOn: 'always_on',
  CustomerBotSettingsDtoOutputBotScheduleModeEnum.customHours: 'custom_hours',
  CustomerBotSettingsDtoOutputBotScheduleModeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
