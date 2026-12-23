// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'studio_settings_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StudioSettingsDtoOutput _$StudioSettingsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StudioSettingsDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'studioName',
      'timezone',
      'currency',
      'address',
      'logoUrl',
      'onboardingCompleted',
    ],
  );
  final val = StudioSettingsDtoOutput(
    studioName: $checkedConvert('studioName', (v) => v as String),
    timezone: $checkedConvert('timezone', (v) => v as String),
    currency: $checkedConvert('currency', (v) => v as String),
    address: $checkedConvert('address', (v) => v as String?),
    logoUrl: $checkedConvert('logoUrl', (v) => v as String?),
    onboardingCompleted: $checkedConvert(
      'onboardingCompleted',
      (v) => v as bool,
    ),
  );
  return val;
});

Map<String, dynamic> _$StudioSettingsDtoOutputToJson(
  StudioSettingsDtoOutput instance,
) => <String, dynamic>{
  'studioName': instance.studioName,
  'timezone': instance.timezone,
  'currency': instance.currency,
  'address': instance.address,
  'logoUrl': instance.logoUrl,
  'onboardingCompleted': instance.onboardingCompleted,
};
