// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'costs_month_dto_output_total.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CostsMonthDtoOutputTotal _$CostsMonthDtoOutputTotalFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CostsMonthDtoOutputTotal', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'amount',
      'budget',
      'forecast',
      'budgetState',
      'previousToDate',
    ],
  );
  final val = CostsMonthDtoOutputTotal(
    amount: $checkedConvert('amount', (v) => (v as num).toInt()),
    budget: $checkedConvert('budget', (v) => (v as num?)?.toInt()),
    forecast: $checkedConvert('forecast', (v) => (v as num).toInt()),
    budgetState: $checkedConvert(
      'budgetState',
      (v) => $enumDecode(
        _$CostsMonthDtoOutputTotalBudgetStateEnumEnumMap,
        v,
        unknownValue:
            CostsMonthDtoOutputTotalBudgetStateEnum.unknownDefaultOpenApi,
      ),
    ),
    previousToDate: $checkedConvert(
      'previousToDate',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CostsMonthDtoOutputTotalToJson(
  CostsMonthDtoOutputTotal instance,
) => <String, dynamic>{
  'amount': instance.amount,
  'budget': instance.budget,
  'forecast': instance.forecast,
  'budgetState':
      _$CostsMonthDtoOutputTotalBudgetStateEnumEnumMap[instance.budgetState]!,
  'previousToDate': instance.previousToDate,
};

const _$CostsMonthDtoOutputTotalBudgetStateEnumEnumMap = {
  CostsMonthDtoOutputTotalBudgetStateEnum.none: 'none',
  CostsMonthDtoOutputTotalBudgetStateEnum.ok: 'ok',
  CostsMonthDtoOutputTotalBudgetStateEnum.warn: 'warn',
  CostsMonthDtoOutputTotalBudgetStateEnum.over: 'over',
  CostsMonthDtoOutputTotalBudgetStateEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
