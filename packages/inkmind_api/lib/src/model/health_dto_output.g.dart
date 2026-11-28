// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthDtoOutput _$HealthDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HealthDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['status', 'database', 'time']);
      final val = HealthDtoOutput(
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$HealthDtoOutputStatusEnumEnumMap,
            v,
            unknownValue: HealthDtoOutputStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        database: $checkedConvert(
          'database',
          (v) => $enumDecode(
            _$HealthDtoOutputDatabaseEnumEnumMap,
            v,
            unknownValue: HealthDtoOutputDatabaseEnum.unknownDefaultOpenApi,
          ),
        ),
        time: $checkedConvert('time', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$HealthDtoOutputToJson(HealthDtoOutput instance) =>
    <String, dynamic>{
      'status': _$HealthDtoOutputStatusEnumEnumMap[instance.status]!,
      'database': _$HealthDtoOutputDatabaseEnumEnumMap[instance.database]!,
      'time': instance.time.toIso8601String(),
    };

const _$HealthDtoOutputStatusEnumEnumMap = {
  HealthDtoOutputStatusEnum.ok: 'ok',
  HealthDtoOutputStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$HealthDtoOutputDatabaseEnumEnumMap = {
  HealthDtoOutputDatabaseEnum.up: 'up',
  HealthDtoOutputDatabaseEnum.down: 'down',
  HealthDtoOutputDatabaseEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
