// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_closure_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateClosureDto _$CreateClosureDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateClosureDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['date']);
      final val = CreateClosureDto(
        date: $checkedConvert('date', (v) => v as String),
        reason: $checkedConvert('reason', (v) => v as String?),
        isRecurring: $checkedConvert('isRecurring', (v) => v as bool?),
        source_: $checkedConvert(
          'source',
          (v) => $enumDecodeNullable(
            _$CreateClosureDtoSource_EnumEnumMap,
            v,
            unknownValue: CreateClosureDtoSource_Enum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CreateClosureDtoToJson(CreateClosureDto instance) =>
    <String, dynamic>{
      'date': instance.date,
      'reason': ?instance.reason,
      'isRecurring': ?instance.isRecurring,
      'source': ?_$CreateClosureDtoSource_EnumEnumMap[instance.source_],
    };

const _$CreateClosureDtoSource_EnumEnumMap = {
  CreateClosureDtoSource_Enum.manual: 'manual',
  CreateClosureDtoSource_Enum.hebcal: 'hebcal',
  CreateClosureDtoSource_Enum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
