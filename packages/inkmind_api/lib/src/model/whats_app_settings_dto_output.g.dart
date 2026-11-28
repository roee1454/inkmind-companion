// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'whats_app_settings_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WhatsAppSettingsDtoOutput _$WhatsAppSettingsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WhatsAppSettingsDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'phoneNumberId',
      'businessAccountId',
      'verifyToken',
      'hasAccessToken',
      'hasAppSecret',
      'hasPhoneNumberId',
      'hasBusinessAccountId',
      'hasVerifyToken',
    ],
  );
  final val = WhatsAppSettingsDtoOutput(
    phoneNumberId: $checkedConvert('phoneNumberId', (v) => v as String),
    businessAccountId: $checkedConvert('businessAccountId', (v) => v as String),
    verifyToken: $checkedConvert('verifyToken', (v) => v as String),
    hasAccessToken: $checkedConvert('hasAccessToken', (v) => v as bool),
    hasAppSecret: $checkedConvert('hasAppSecret', (v) => v as bool),
    hasPhoneNumberId: $checkedConvert('hasPhoneNumberId', (v) => v as bool),
    hasBusinessAccountId: $checkedConvert(
      'hasBusinessAccountId',
      (v) => v as bool,
    ),
    hasVerifyToken: $checkedConvert('hasVerifyToken', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$WhatsAppSettingsDtoOutputToJson(
  WhatsAppSettingsDtoOutput instance,
) => <String, dynamic>{
  'phoneNumberId': instance.phoneNumberId,
  'businessAccountId': instance.businessAccountId,
  'verifyToken': instance.verifyToken,
  'hasAccessToken': instance.hasAccessToken,
  'hasAppSecret': instance.hasAppSecret,
  'hasPhoneNumberId': instance.hasPhoneNumberId,
  'hasBusinessAccountId': instance.hasBusinessAccountId,
  'hasVerifyToken': instance.hasVerifyToken,
};
