// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_time_block_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTimeBlockDto _$CreateTimeBlockDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateTimeBlockDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['staffId', 'startTime', 'endTime']);
      final val = CreateTimeBlockDto(
        staffId: $checkedConvert('staffId', (v) => v as String),
        startTime: $checkedConvert(
          'startTime',
          (v) => DateTime.parse(v as String),
        ),
        endTime: $checkedConvert('endTime', (v) => DateTime.parse(v as String)),
        reason: $checkedConvert('reason', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CreateTimeBlockDtoToJson(CreateTimeBlockDto instance) =>
    <String, dynamic>{
      'staffId': instance.staffId,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime.toIso8601String(),
      'reason': ?instance.reason,
    };
