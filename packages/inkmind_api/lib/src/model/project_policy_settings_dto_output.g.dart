// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_policy_settings_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectPolicySettingsDtoOutput _$ProjectPolicySettingsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectPolicySettingsDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'touchUpPolicy',
      'touchUpFreeDays',
      'depositApplication',
      'depositPerSession',
      'healingPeriodDays',
      'consultationFollowupDays',
      'consultationLostAfterDays',
      'inquiryLostAfterDays',
      'dormantAfterMonths',
      'postProjectFeedback',
      'easyReviewLink',
    ],
  );
  final val = ProjectPolicySettingsDtoOutput(
    touchUpPolicy: $checkedConvert(
      'touchUpPolicy',
      (v) => $enumDecodeNullable(
        _$ProjectPolicySettingsDtoOutputTouchUpPolicyEnumEnumMap,
        v,
        unknownValue: ProjectPolicySettingsDtoOutputTouchUpPolicyEnum
            .unknownDefaultOpenApi,
      ),
    ),
    touchUpFreeDays: $checkedConvert(
      'touchUpFreeDays',
      (v) => (v as num?)?.toInt(),
    ),
    depositApplication: $checkedConvert(
      'depositApplication',
      (v) => $enumDecodeNullable(
        _$ProjectPolicySettingsDtoOutputDepositApplicationEnumEnumMap,
        v,
        unknownValue: ProjectPolicySettingsDtoOutputDepositApplicationEnum
            .unknownDefaultOpenApi,
      ),
    ),
    depositPerSession: $checkedConvert(
      'depositPerSession',
      (v) => $enumDecodeNullable(
        _$ProjectPolicySettingsDtoOutputDepositPerSessionEnumEnumMap,
        v,
        unknownValue: ProjectPolicySettingsDtoOutputDepositPerSessionEnum
            .unknownDefaultOpenApi,
      ),
    ),
    healingPeriodDays: $checkedConvert(
      'healingPeriodDays',
      (v) => (v as num?)?.toInt(),
    ),
    consultationFollowupDays: $checkedConvert(
      'consultationFollowupDays',
      (v) => (v as num?)?.toInt(),
    ),
    consultationLostAfterDays: $checkedConvert(
      'consultationLostAfterDays',
      (v) => (v as num?)?.toInt(),
    ),
    inquiryLostAfterDays: $checkedConvert(
      'inquiryLostAfterDays',
      (v) => (v as num?)?.toInt(),
    ),
    dormantAfterMonths: $checkedConvert(
      'dormantAfterMonths',
      (v) => (v as num?)?.toInt(),
    ),
    postProjectFeedback: $checkedConvert(
      'postProjectFeedback',
      (v) => $enumDecodeNullable(
        _$ProjectPolicySettingsDtoOutputPostProjectFeedbackEnumEnumMap,
        v,
        unknownValue: ProjectPolicySettingsDtoOutputPostProjectFeedbackEnum
            .unknownDefaultOpenApi,
      ),
    ),
    easyReviewLink: $checkedConvert('easyReviewLink', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ProjectPolicySettingsDtoOutputToJson(
  ProjectPolicySettingsDtoOutput instance,
) => <String, dynamic>{
  'touchUpPolicy':
      _$ProjectPolicySettingsDtoOutputTouchUpPolicyEnumEnumMap[instance
          .touchUpPolicy],
  'touchUpFreeDays': instance.touchUpFreeDays,
  'depositApplication':
      _$ProjectPolicySettingsDtoOutputDepositApplicationEnumEnumMap[instance
          .depositApplication],
  'depositPerSession':
      _$ProjectPolicySettingsDtoOutputDepositPerSessionEnumEnumMap[instance
          .depositPerSession],
  'healingPeriodDays': instance.healingPeriodDays,
  'consultationFollowupDays': instance.consultationFollowupDays,
  'consultationLostAfterDays': instance.consultationLostAfterDays,
  'inquiryLostAfterDays': instance.inquiryLostAfterDays,
  'dormantAfterMonths': instance.dormantAfterMonths,
  'postProjectFeedback':
      _$ProjectPolicySettingsDtoOutputPostProjectFeedbackEnumEnumMap[instance
          .postProjectFeedback],
  'easyReviewLink': instance.easyReviewLink,
};

const _$ProjectPolicySettingsDtoOutputTouchUpPolicyEnumEnumMap = {
  ProjectPolicySettingsDtoOutputTouchUpPolicyEnum.freeWithinDays:
      'free_within_days',
  ProjectPolicySettingsDtoOutputTouchUpPolicyEnum.charged: 'charged',
  ProjectPolicySettingsDtoOutputTouchUpPolicyEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectPolicySettingsDtoOutputDepositApplicationEnumEnumMap = {
  ProjectPolicySettingsDtoOutputDepositApplicationEnum.firstSession:
      'first_session',
  ProjectPolicySettingsDtoOutputDepositApplicationEnum.lastSession:
      'last_session',
  ProjectPolicySettingsDtoOutputDepositApplicationEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectPolicySettingsDtoOutputDepositPerSessionEnumEnumMap = {
  ProjectPolicySettingsDtoOutputDepositPerSessionEnum.required_: 'required',
  ProjectPolicySettingsDtoOutputDepositPerSessionEnum.notRequired:
      'not_required',
  ProjectPolicySettingsDtoOutputDepositPerSessionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectPolicySettingsDtoOutputPostProjectFeedbackEnumEnumMap = {
  ProjectPolicySettingsDtoOutputPostProjectFeedbackEnum.reviewLinks:
      'review_links',
  ProjectPolicySettingsDtoOutputPostProjectFeedbackEnum.npsThenReview:
      'nps_then_review',
  ProjectPolicySettingsDtoOutputPostProjectFeedbackEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
