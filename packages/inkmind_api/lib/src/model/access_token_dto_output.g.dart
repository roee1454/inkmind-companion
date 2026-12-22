// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'access_token_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccessTokenDtoOutput _$AccessTokenDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AccessTokenDtoOutput', json, ($checkedConvert) {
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
    ],
  );
  final val = AccessTokenDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    prefix: $checkedConvert('prefix', (v) => v as String),
    access: $checkedConvert(
      'access',
      (v) => $enumDecode(
        _$AccessTokenDtoOutputAccessEnumEnumMap,
        v,
        unknownValue: AccessTokenDtoOutputAccessEnum.unknownDefaultOpenApi,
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
  );
  return val;
});

Map<String, dynamic> _$AccessTokenDtoOutputToJson(
  AccessTokenDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'prefix': instance.prefix,
  'access': _$AccessTokenDtoOutputAccessEnumEnumMap[instance.access]!,
  'expiresAt': instance.expiresAt?.toIso8601String(),
  'lastUsedAt': instance.lastUsedAt?.toIso8601String(),
  'revokedAt': instance.revokedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$AccessTokenDtoOutputAccessEnumEnumMap = {
  AccessTokenDtoOutputAccessEnum.read: 'read',
  AccessTokenDtoOutputAccessEnum.staff: 'staff',
  AccessTokenDtoOutputAccessEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
