// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_policy_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdatePolicySettingsDto _$UpdatePolicySettingsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdatePolicySettingsDto', json, ($checkedConvert) {
  final val = UpdatePolicySettingsDto(
    paymentInstructions: $checkedConvert(
      'paymentInstructions',
      (v) => v as String?,
    ),
    reviewLink: $checkedConvert('reviewLink', (v) => v as String?),
    cancellationCutoffHours: $checkedConvert(
      'cancellationCutoffHours',
      (v) => (v as num?)?.toInt(),
    ),
    healthDeclarationFormUrl: $checkedConvert(
      'healthDeclarationFormUrl',
      (v) => v as String?,
    ),
    healthDeclarationValidityMonths: $checkedConvert(
      'healthDeclarationValidityMonths',
      (v) => (v as num?)?.toInt(),
    ),
    depositRequired: $checkedConvert('depositRequired', (v) => v as bool?),
    depositAmount: $checkedConvert(
      'depositAmount',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$UpdatePolicySettingsDtoToJson(
  UpdatePolicySettingsDto instance,
) => <String, dynamic>{
  'paymentInstructions': ?instance.paymentInstructions,
  'reviewLink': ?instance.reviewLink,
  'cancellationCutoffHours': ?instance.cancellationCutoffHours,
  'healthDeclarationFormUrl': ?instance.healthDeclarationFormUrl,
  'healthDeclarationValidityMonths': ?instance.healthDeclarationValidityMonths,
  'depositRequired': ?instance.depositRequired,
  'depositAmount': ?instance.depositAmount,
};
