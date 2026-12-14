// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_access_token_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateAccessTokenDto _$CreateAccessTokenDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateAccessTokenDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name']);
  final val = CreateAccessTokenDto(
    name: $checkedConvert('name', (v) => v as String),
    expiresInDays: $checkedConvert(
      'expiresInDays',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CreateAccessTokenDtoToJson(
  CreateAccessTokenDto instance,
) => <String, dynamic>{
  'name': instance.name,
  'expiresInDays': ?instance.expiresInDays,
};
