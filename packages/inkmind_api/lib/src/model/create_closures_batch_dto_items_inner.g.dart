// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_closures_batch_dto_items_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateClosuresBatchDtoItemsInner _$CreateClosuresBatchDtoItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateClosuresBatchDtoItemsInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['date']);
  final val = CreateClosuresBatchDtoItemsInner(
    date: $checkedConvert('date', (v) => v as String),
    reason: $checkedConvert('reason', (v) => v as String?),
    isRecurring: $checkedConvert('isRecurring', (v) => v as bool?),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecodeNullable(
        _$CreateClosuresBatchDtoItemsInnerSource_EnumEnumMap,
        v,
        unknownValue:
            CreateClosuresBatchDtoItemsInnerSource_Enum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CreateClosuresBatchDtoItemsInnerToJson(
  CreateClosuresBatchDtoItemsInner instance,
) => <String, dynamic>{
  'date': instance.date,
  'reason': ?instance.reason,
  'isRecurring': ?instance.isRecurring,
  'source':
      ?_$CreateClosuresBatchDtoItemsInnerSource_EnumEnumMap[instance.source_],
};

const _$CreateClosuresBatchDtoItemsInnerSource_EnumEnumMap = {
  CreateClosuresBatchDtoItemsInnerSource_Enum.manual: 'manual',
  CreateClosuresBatchDtoItemsInnerSource_Enum.hebcal: 'hebcal',
  CreateClosuresBatchDtoItemsInnerSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
