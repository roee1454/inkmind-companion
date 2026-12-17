// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyDtoOutput _$PasskeyDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PasskeyDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'deviceName',
          'backedUp',
          'createdAt',
          'lastUsedAt',
        ],
      );
      final val = PasskeyDtoOutput(
        id: $checkedConvert('id', (v) => v as String),
        deviceName: $checkedConvert('deviceName', (v) => v as String),
        backedUp: $checkedConvert('backedUp', (v) => v as bool),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        lastUsedAt: $checkedConvert(
          'lastUsedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PasskeyDtoOutputToJson(PasskeyDtoOutput instance) =>
    <String, dynamic>{
      'id': instance.id,
      'deviceName': instance.deviceName,
      'backedUp': instance.backedUp,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastUsedAt': instance.lastUsedAt?.toIso8601String(),
    };
