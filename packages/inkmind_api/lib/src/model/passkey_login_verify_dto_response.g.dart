// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_login_verify_dto_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyLoginVerifyDtoResponse _$PasskeyLoginVerifyDtoResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasskeyLoginVerifyDtoResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'rawId', 'type', 'response']);
  final val = PasskeyLoginVerifyDtoResponse(
    id: $checkedConvert('id', (v) => v as String),
    rawId: $checkedConvert('rawId', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$PasskeyLoginVerifyDtoResponseTypeEnumEnumMap,
        v,
        unknownValue:
            PasskeyLoginVerifyDtoResponseTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    response: $checkedConvert(
      'response',
      (v) =>
          (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
    ),
  );
  return val;
});

Map<String, dynamic> _$PasskeyLoginVerifyDtoResponseToJson(
  PasskeyLoginVerifyDtoResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'rawId': instance.rawId,
  'type': _$PasskeyLoginVerifyDtoResponseTypeEnumEnumMap[instance.type]!,
  'response': instance.response,
};

const _$PasskeyLoginVerifyDtoResponseTypeEnumEnumMap = {
  PasskeyLoginVerifyDtoResponseTypeEnum.publicKey: 'public-key',
  PasskeyLoginVerifyDtoResponseTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
