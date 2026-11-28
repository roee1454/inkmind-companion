// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'policy_settings_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PolicySettingsDtoOutput _$PolicySettingsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PolicySettingsDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'paymentInstructions',
      'reviewLink',
      'cancellationCutoffHours',
      'healthDeclarationFormUrl',
      'healthDeclarationValidityMonths',
      'depositRequired',
      'depositAmount',
    ],
  );
  final val = PolicySettingsDtoOutput(
    paymentInstructions: $checkedConvert(
      'paymentInstructions',
      (v) => v as String?,
    ),
    reviewLink: $checkedConvert('reviewLink', (v) => v as String?),
    cancellationCutoffHours: $checkedConvert(
      'cancellationCutoffHours',
      (v) => (v as num).toInt(),
    ),
    healthDeclarationFormUrl: $checkedConvert(
      'healthDeclarationFormUrl',
      (v) => v as String?,
    ),
    healthDeclarationValidityMonths: $checkedConvert(
      'healthDeclarationValidityMonths',
      (v) => (v as num).toInt(),
    ),
    depositRequired: $checkedConvert('depositRequired', (v) => v as bool),
    depositAmount: $checkedConvert(
      'depositAmount',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$PolicySettingsDtoOutputToJson(
  PolicySettingsDtoOutput instance,
) => <String, dynamic>{
  'paymentInstructions': instance.paymentInstructions,
  'reviewLink': instance.reviewLink,
  'cancellationCutoffHours': instance.cancellationCutoffHours,
  'healthDeclarationFormUrl': instance.healthDeclarationFormUrl,
  'healthDeclarationValidityMonths': instance.healthDeclarationValidityMonths,
  'depositRequired': instance.depositRequired,
  'depositAmount': instance.depositAmount,
};
