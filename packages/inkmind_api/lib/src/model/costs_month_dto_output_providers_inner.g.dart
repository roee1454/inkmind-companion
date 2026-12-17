// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'costs_month_dto_output_providers_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostsMonthDtoOutputProvidersInner _$CostsMonthDtoOutputProvidersInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CostsMonthDtoOutputProvidersInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'provider',
      'status',
      'estimated',
      'syncedAt',
      'error',
      'amount',
      'budget',
      'forecast',
      'budgetState',
      'overSince',
      'projectedOverOn',
      'lines',
      'allowances',
      'daily',
    ],
  );
  final val = CostsMonthDtoOutputProvidersInner(
    provider: $checkedConvert(
      'provider',
      (v) => $enumDecode(
        _$CostsMonthDtoOutputProvidersInnerProviderEnumEnumMap,
        v,
        unknownValue:
            CostsMonthDtoOutputProvidersInnerProviderEnum.unknownDefaultOpenApi,
      ),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$CostsMonthDtoOutputProvidersInnerStatusEnumEnumMap,
        v,
        unknownValue:
            CostsMonthDtoOutputProvidersInnerStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    estimated: $checkedConvert('estimated', (v) => v as bool),
    syncedAt: $checkedConvert(
      'syncedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    error: $checkedConvert(
      'error',
      (v) => v == null
          ? null
          : CostsMonthDtoOutputProvidersInnerError.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    amount: $checkedConvert('amount', (v) => (v as num).toInt()),
    budget: $checkedConvert('budget', (v) => (v as num?)?.toInt()),
    forecast: $checkedConvert('forecast', (v) => (v as num).toInt()),
    budgetState: $checkedConvert(
      'budgetState',
      (v) => $enumDecode(
        _$CostsMonthDtoOutputProvidersInnerBudgetStateEnumEnumMap,
        v,
        unknownValue: CostsMonthDtoOutputProvidersInnerBudgetStateEnum
            .unknownDefaultOpenApi,
      ),
    ),
    overSince: $checkedConvert(
      'overSince',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    projectedOverOn: $checkedConvert(
      'projectedOverOn',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CostsMonthDtoOutputProvidersInnerLinesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    allowances: $checkedConvert(
      'allowances',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CostsMonthDtoOutputProvidersInnerAllowancesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    daily: $checkedConvert(
      'daily',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CostsMonthDtoOutputProvidersInnerDailyInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CostsMonthDtoOutputProvidersInnerToJson(
  CostsMonthDtoOutputProvidersInner instance,
) => <String, dynamic>{
  'provider':
      _$CostsMonthDtoOutputProvidersInnerProviderEnumEnumMap[instance
          .provider]!,
  'status':
      _$CostsMonthDtoOutputProvidersInnerStatusEnumEnumMap[instance.status]!,
  'estimated': instance.estimated,
  'syncedAt': instance.syncedAt?.toIso8601String(),
  'error': instance.error?.toJson(),
  'amount': instance.amount,
  'budget': instance.budget,
  'forecast': instance.forecast,
  'budgetState':
      _$CostsMonthDtoOutputProvidersInnerBudgetStateEnumEnumMap[instance
          .budgetState]!,
  'overSince': instance.overSince?.toIso8601String(),
  'projectedOverOn': instance.projectedOverOn?.toIso8601String(),
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'allowances': instance.allowances.map((e) => e.toJson()).toList(),
  'daily': instance.daily.map((e) => e.toJson()).toList(),
};

const _$CostsMonthDtoOutputProvidersInnerProviderEnumEnumMap = {
  CostsMonthDtoOutputProvidersInnerProviderEnum.claude: 'claude',
  CostsMonthDtoOutputProvidersInnerProviderEnum.whatsapp: 'whatsapp',
  CostsMonthDtoOutputProvidersInnerProviderEnum.groq: 'groq',
  CostsMonthDtoOutputProvidersInnerProviderEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CostsMonthDtoOutputProvidersInnerStatusEnumEnumMap = {
  CostsMonthDtoOutputProvidersInnerStatusEnum.ok: 'ok',
  CostsMonthDtoOutputProvidersInnerStatusEnum.notConfigured: 'not_configured',
  CostsMonthDtoOutputProvidersInnerStatusEnum.pending: 'pending',
  CostsMonthDtoOutputProvidersInnerStatusEnum.failed: 'failed',
  CostsMonthDtoOutputProvidersInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CostsMonthDtoOutputProvidersInnerBudgetStateEnumEnumMap = {
  CostsMonthDtoOutputProvidersInnerBudgetStateEnum.none: 'none',
  CostsMonthDtoOutputProvidersInnerBudgetStateEnum.ok: 'ok',
  CostsMonthDtoOutputProvidersInnerBudgetStateEnum.warn: 'warn',
  CostsMonthDtoOutputProvidersInnerBudgetStateEnum.over: 'over',
  CostsMonthDtoOutputProvidersInnerBudgetStateEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
