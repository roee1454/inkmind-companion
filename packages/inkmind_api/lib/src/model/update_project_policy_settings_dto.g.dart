// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_project_policy_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateProjectPolicySettingsDto _$UpdateProjectPolicySettingsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateProjectPolicySettingsDto', json, ($checkedConvert) {
  final val = UpdateProjectPolicySettingsDto(
    touchUpPolicy: $checkedConvert(
      'touchUpPolicy',
      (v) => $enumDecodeNullable(
        _$UpdateProjectPolicySettingsDtoTouchUpPolicyEnumEnumMap,
        v,
        unknownValue: UpdateProjectPolicySettingsDtoTouchUpPolicyEnum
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
        _$UpdateProjectPolicySettingsDtoDepositApplicationEnumEnumMap,
        v,
        unknownValue: UpdateProjectPolicySettingsDtoDepositApplicationEnum
            .unknownDefaultOpenApi,
      ),
    ),
    depositPerSession: $checkedConvert(
      'depositPerSession',
      (v) => $enumDecodeNullable(
        _$UpdateProjectPolicySettingsDtoDepositPerSessionEnumEnumMap,
        v,
        unknownValue: UpdateProjectPolicySettingsDtoDepositPerSessionEnum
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
        _$UpdateProjectPolicySettingsDtoPostProjectFeedbackEnumEnumMap,
        v,
        unknownValue: UpdateProjectPolicySettingsDtoPostProjectFeedbackEnum
            .unknownDefaultOpenApi,
      ),
    ),
    easyReviewLink: $checkedConvert('easyReviewLink', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$UpdateProjectPolicySettingsDtoToJson(
  UpdateProjectPolicySettingsDto instance,
) => <String, dynamic>{
  'touchUpPolicy':
      ?_$UpdateProjectPolicySettingsDtoTouchUpPolicyEnumEnumMap[instance
          .touchUpPolicy],
  'touchUpFreeDays': ?instance.touchUpFreeDays,
  'depositApplication':
      ?_$UpdateProjectPolicySettingsDtoDepositApplicationEnumEnumMap[instance
          .depositApplication],
  'depositPerSession':
      ?_$UpdateProjectPolicySettingsDtoDepositPerSessionEnumEnumMap[instance
          .depositPerSession],
  'healingPeriodDays': ?instance.healingPeriodDays,
  'consultationFollowupDays': ?instance.consultationFollowupDays,
  'consultationLostAfterDays': ?instance.consultationLostAfterDays,
  'inquiryLostAfterDays': ?instance.inquiryLostAfterDays,
  'dormantAfterMonths': ?instance.dormantAfterMonths,
  'postProjectFeedback':
      ?_$UpdateProjectPolicySettingsDtoPostProjectFeedbackEnumEnumMap[instance
          .postProjectFeedback],
  'easyReviewLink': ?instance.easyReviewLink,
};

const _$UpdateProjectPolicySettingsDtoTouchUpPolicyEnumEnumMap = {
  UpdateProjectPolicySettingsDtoTouchUpPolicyEnum.freeWithinDays:
      'free_within_days',
  UpdateProjectPolicySettingsDtoTouchUpPolicyEnum.charged: 'charged',
  UpdateProjectPolicySettingsDtoTouchUpPolicyEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$UpdateProjectPolicySettingsDtoDepositApplicationEnumEnumMap = {
  UpdateProjectPolicySettingsDtoDepositApplicationEnum.firstSession:
      'first_session',
  UpdateProjectPolicySettingsDtoDepositApplicationEnum.lastSession:
      'last_session',
  UpdateProjectPolicySettingsDtoDepositApplicationEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$UpdateProjectPolicySettingsDtoDepositPerSessionEnumEnumMap = {
  UpdateProjectPolicySettingsDtoDepositPerSessionEnum.required_: 'required',
  UpdateProjectPolicySettingsDtoDepositPerSessionEnum.notRequired:
      'not_required',
  UpdateProjectPolicySettingsDtoDepositPerSessionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$UpdateProjectPolicySettingsDtoPostProjectFeedbackEnumEnumMap = {
  UpdateProjectPolicySettingsDtoPostProjectFeedbackEnum.reviewLinks:
      'review_links',
  UpdateProjectPolicySettingsDtoPostProjectFeedbackEnum.npsThenReview:
      'nps_then_review',
  UpdateProjectPolicySettingsDtoPostProjectFeedbackEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
