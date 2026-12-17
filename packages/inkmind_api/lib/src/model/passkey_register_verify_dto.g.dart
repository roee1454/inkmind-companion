// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_register_verify_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyRegisterVerifyDto _$PasskeyRegisterVerifyDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasskeyRegisterVerifyDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['response', 'deviceName']);
  final val = PasskeyRegisterVerifyDto(
    response: $checkedConvert(
      'response',
      (v) => PasskeyLoginVerifyDtoResponse.fromJson(v as Map<String, dynamic>),
    ),
    deviceName: $checkedConvert('deviceName', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$PasskeyRegisterVerifyDtoToJson(
  PasskeyRegisterVerifyDto instance,
) => <String, dynamic>{
  'response': instance.response.toJson(),
  'deviceName': instance.deviceName,
};
