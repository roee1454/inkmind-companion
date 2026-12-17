// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'costs_month_dto_output_exchange_rate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostsMonthDtoOutputExchangeRate _$CostsMonthDtoOutputExchangeRateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CostsMonthDtoOutputExchangeRate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['value', 'source', 'date']);
  final val = CostsMonthDtoOutputExchangeRate(
    value: $checkedConvert('value', (v) => v as num),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(
        _$CostsMonthDtoOutputExchangeRateSource_EnumEnumMap,
        v,
        unknownValue:
            CostsMonthDtoOutputExchangeRateSource_Enum.unknownDefaultOpenApi,
      ),
    ),
    date: $checkedConvert(
      'date',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$CostsMonthDtoOutputExchangeRateToJson(
  CostsMonthDtoOutputExchangeRate instance,
) => <String, dynamic>{
  'value': instance.value,
  'source':
      _$CostsMonthDtoOutputExchangeRateSource_EnumEnumMap[instance.source_]!,
  'date': instance.date?.toIso8601String(),
};

const _$CostsMonthDtoOutputExchangeRateSource_EnumEnumMap = {
  CostsMonthDtoOutputExchangeRateSource_Enum.boi: 'boi',
  CostsMonthDtoOutputExchangeRateSource_Enum.ecb: 'ecb',
  CostsMonthDtoOutputExchangeRateSource_Enum.manual: 'manual',
  CostsMonthDtoOutputExchangeRateSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
