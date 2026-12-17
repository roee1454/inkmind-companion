// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'costs_month_dto_output_providers_inner_daily_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostsMonthDtoOutputProvidersInnerDailyInner
_$CostsMonthDtoOutputProvidersInnerDailyInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CostsMonthDtoOutputProvidersInnerDailyInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['day', 'amount', 'volume']);
  final val = CostsMonthDtoOutputProvidersInnerDailyInner(
    day: $checkedConvert('day', (v) => (v as num).toInt()),
    amount: $checkedConvert('amount', (v) => v as num),
    volume: $checkedConvert('volume', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$CostsMonthDtoOutputProvidersInnerDailyInnerToJson(
  CostsMonthDtoOutputProvidersInnerDailyInner instance,
) => <String, dynamic>{
  'day': instance.day,
  'amount': instance.amount,
  'volume': instance.volume,
};
