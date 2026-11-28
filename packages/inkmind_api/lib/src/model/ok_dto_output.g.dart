// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ok_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OkDtoOutput _$OkDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OkDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['ok']);
      final val = OkDtoOutput(ok: $checkedConvert('ok', (v) => v as bool));
      return val;
    });

Map<String, dynamic> _$OkDtoOutputToJson(OkDtoOutput instance) =>
    <String, dynamic>{'ok': instance.ok};
