// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'created_access_token_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreatedAccessTokenDtoOutput _$CreatedAccessTokenDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreatedAccessTokenDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'prefix',
      'access',
      'expiresAt',
      'lastUsedAt',
      'revokedAt',
      'createdAt',
      'token',
    ],
  );
  final val = CreatedAccessTokenDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    prefix: $checkedConvert('prefix', (v) => v as String),
    access: $checkedConvert(
      'access',
      (v) => $enumDecode(
        _$CreatedAccessTokenDtoOutputAccessEnumEnumMap,
        v,
        unknownValue:
            CreatedAccessTokenDtoOutputAccessEnum.unknownDefaultOpenApi,
      ),
    ),
    expiresAt: $checkedConvert(
      'expiresAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lastUsedAt: $checkedConvert(
      'lastUsedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    revokedAt: $checkedConvert(
      'revokedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    token: $checkedConvert('token', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreatedAccessTokenDtoOutputToJson(
  CreatedAccessTokenDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'prefix': instance.prefix,
  'access': _$CreatedAccessTokenDtoOutputAccessEnumEnumMap[instance.access]!,
  'expiresAt': instance.expiresAt?.toIso8601String(),
  'lastUsedAt': instance.lastUsedAt?.toIso8601String(),
  'revokedAt': instance.revokedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'token': instance.token,
};

const _$CreatedAccessTokenDtoOutputAccessEnumEnumMap = {
  CreatedAccessTokenDtoOutputAccessEnum.read: 'read',
  CreatedAccessTokenDtoOutputAccessEnum.staff: 'staff',
  CreatedAccessTokenDtoOutputAccessEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
