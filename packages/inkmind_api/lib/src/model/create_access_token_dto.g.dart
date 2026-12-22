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
    access: $checkedConvert(
      'access',
      (v) => $enumDecodeNullable(
        _$CreateAccessTokenDtoAccessEnumEnumMap,
        v,
        unknownValue: CreateAccessTokenDtoAccessEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$CreateAccessTokenDtoToJson(
  CreateAccessTokenDto instance,
) => <String, dynamic>{
  'name': instance.name,
  'expiresInDays': ?instance.expiresInDays,
  'access': ?_$CreateAccessTokenDtoAccessEnumEnumMap[instance.access],
};

const _$CreateAccessTokenDtoAccessEnumEnumMap = {
  CreateAccessTokenDtoAccessEnum.read: 'read',
  CreateAccessTokenDtoAccessEnum.staff: 'staff',
  CreateAccessTokenDtoAccessEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
