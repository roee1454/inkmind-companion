// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_login_verify_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyLoginVerifyDto _$PasskeyLoginVerifyDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasskeyLoginVerifyDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['challengeId', 'response']);
  final val = PasskeyLoginVerifyDto(
    challengeId: $checkedConvert('challengeId', (v) => v as String),
    response: $checkedConvert(
      'response',
      (v) => PasskeyLoginVerifyDtoResponse.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$PasskeyLoginVerifyDtoToJson(
  PasskeyLoginVerifyDto instance,
) => <String, dynamic>{
  'challengeId': instance.challengeId,
  'response': instance.response.toJson(),
};
