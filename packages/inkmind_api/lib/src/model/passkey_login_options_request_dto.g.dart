// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_login_options_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyLoginOptionsRequestDto _$PasskeyLoginOptionsRequestDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasskeyLoginOptionsRequestDto', json, ($checkedConvert) {
  final val = PasskeyLoginOptionsRequestDto(
    credentialId: $checkedConvert('credentialId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PasskeyLoginOptionsRequestDtoToJson(
  PasskeyLoginOptionsRequestDto instance,
) => <String, dynamic>{'credentialId': ?instance.credentialId};
