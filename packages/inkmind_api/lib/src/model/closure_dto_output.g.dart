// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'closure_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClosureDtoOutput _$ClosureDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ClosureDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'date',
          'reason',
          'isRecurring',
          'source',
          'holidayKey',
        ],
      );
      final val = ClosureDtoOutput(
        id: $checkedConvert('id', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        reason: $checkedConvert('reason', (v) => v as String?),
        isRecurring: $checkedConvert('isRecurring', (v) => v as bool),
        source_: $checkedConvert(
          'source',
          (v) => $enumDecode(
            _$ClosureDtoOutputSource_EnumEnumMap,
            v,
            unknownValue: ClosureDtoOutputSource_Enum.unknownDefaultOpenApi,
          ),
        ),
        holidayKey: $checkedConvert('holidayKey', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$ClosureDtoOutputToJson(ClosureDtoOutput instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date,
      'reason': instance.reason,
      'isRecurring': instance.isRecurring,
      'source': _$ClosureDtoOutputSource_EnumEnumMap[instance.source_]!,
      'holidayKey': instance.holidayKey,
    };

const _$ClosureDtoOutputSource_EnumEnumMap = {
  ClosureDtoOutputSource_Enum.manual: 'manual',
  ClosureDtoOutputSource_Enum.hebcal: 'hebcal',
  ClosureDtoOutputSource_Enum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
