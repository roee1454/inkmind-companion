// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'costs_month_dto_output_providers_inner_lines_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostsMonthDtoOutputProvidersInnerLinesInner
_$CostsMonthDtoOutputProvidersInnerLinesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CostsMonthDtoOutputProvidersInnerLinesInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['key', 'label', 'detail', 'amount']);
  final val = CostsMonthDtoOutputProvidersInnerLinesInner(
    key: $checkedConvert('key', (v) => v as String),
    label: $checkedConvert('label', (v) => v as String),
    detail: $checkedConvert('detail', (v) => v as String?),
    amount: $checkedConvert('amount', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$CostsMonthDtoOutputProvidersInnerLinesInnerToJson(
  CostsMonthDtoOutputProvidersInnerLinesInner instance,
) => <String, dynamic>{
  'key': instance.key,
  'label': instance.label,
  'detail': instance.detail,
  'amount': instance.amount,
};
