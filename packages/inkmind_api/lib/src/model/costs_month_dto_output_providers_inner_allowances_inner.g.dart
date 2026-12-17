// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'costs_month_dto_output_providers_inner_allowances_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostsMonthDtoOutputProvidersInnerAllowancesInner
_$CostsMonthDtoOutputProvidersInnerAllowancesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CostsMonthDtoOutputProvidersInnerAllowancesInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'key',
      'label',
      'used',
      'limit',
      'unit',
      'state',
      'resetsAt',
    ],
  );
  final val = CostsMonthDtoOutputProvidersInnerAllowancesInner(
    key: $checkedConvert('key', (v) => v as String),
    label: $checkedConvert('label', (v) => v as String),
    used: $checkedConvert('used', (v) => (v as num).toInt()),
    limit: $checkedConvert('limit', (v) => (v as num).toInt()),
    unit: $checkedConvert(
      'unit',
      (v) => $enumDecode(
        _$CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnumEnumMap,
        v,
        unknownValue: CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum
            .unknownDefaultOpenApi,
      ),
    ),
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(
        _$CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnumEnumMap,
        v,
        unknownValue: CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum
            .unknownDefaultOpenApi,
      ),
    ),
    resetsAt: $checkedConvert(
      'resetsAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CostsMonthDtoOutputProvidersInnerAllowancesInnerToJson(
  CostsMonthDtoOutputProvidersInnerAllowancesInner instance,
) => <String, dynamic>{
  'key': instance.key,
  'label': instance.label,
  'used': instance.used,
  'limit': instance.limit,
  'unit':
      _$CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnumEnumMap[instance
          .unit]!,
  'state':
      _$CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnumEnumMap[instance
          .state]!,
  'resetsAt': instance.resetsAt?.toIso8601String(),
};

const _$CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnumEnumMap = {
  CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum.messages: 'messages',
  CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum.seconds: 'seconds',
  CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum.requests: 'requests',
  CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum
          .unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnumEnumMap = {
  CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum.ok: 'ok',
  CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum.warn: 'warn',
  CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum.over: 'over',
  CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum
          .unknownDefaultOpenApi:
      'unknown_default_open_api',
};
