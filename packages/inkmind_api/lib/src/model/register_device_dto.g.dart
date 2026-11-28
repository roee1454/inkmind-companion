// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_device_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterDeviceDto _$RegisterDeviceDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegisterDeviceDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['platform', 'token']);
      final val = RegisterDeviceDto(
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(
            _$RegisterDeviceDtoPlatformEnumEnumMap,
            v,
            unknownValue: RegisterDeviceDtoPlatformEnum.unknownDefaultOpenApi,
          ),
        ),
        token: $checkedConvert('token', (v) => v as String),
        p256dh: $checkedConvert('p256dh', (v) => v as String?),
        auth: $checkedConvert('auth', (v) => v as String?),
        userAgent: $checkedConvert('userAgent', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$RegisterDeviceDtoToJson(RegisterDeviceDto instance) =>
    <String, dynamic>{
      'platform': _$RegisterDeviceDtoPlatformEnumEnumMap[instance.platform]!,
      'token': instance.token,
      'p256dh': ?instance.p256dh,
      'auth': ?instance.auth,
      'userAgent': ?instance.userAgent,
    };

const _$RegisterDeviceDtoPlatformEnumEnumMap = {
  RegisterDeviceDtoPlatformEnum.webPush: 'web_push',
  RegisterDeviceDtoPlatformEnum.apns: 'apns',
  RegisterDeviceDtoPlatformEnum.fcm: 'fcm',
  RegisterDeviceDtoPlatformEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
