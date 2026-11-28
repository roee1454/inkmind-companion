// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'affected_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AffectedDtoOutput _$AffectedDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AffectedDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['affected']);
      final val = AffectedDtoOutput(
        affected: $checkedConvert('affected', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AffectedDtoOutputToJson(AffectedDtoOutput instance) =>
    <String, dynamic>{'affected': instance.affected};
