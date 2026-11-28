// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceDtoOutput _$DeviceDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeviceDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id']);
      final val = DeviceDtoOutput(
        id: $checkedConvert('id', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DeviceDtoOutputToJson(DeviceDtoOutput instance) =>
    <String, dynamic>{'id': instance.id};
