// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_finance_dto_output_balance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectFinanceDtoOutputBalance _$ProjectFinanceDtoOutputBalanceFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectFinanceDtoOutputBalance', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['billed', 'paid', 'refunded', 'due', 'credit'],
  );
  final val = ProjectFinanceDtoOutputBalance(
    billed: $checkedConvert('billed', (v) => (v as num).toInt()),
    paid: $checkedConvert('paid', (v) => (v as num).toInt()),
    refunded: $checkedConvert('refunded', (v) => (v as num).toInt()),
    due: $checkedConvert('due', (v) => (v as num).toInt()),
    credit: $checkedConvert('credit', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ProjectFinanceDtoOutputBalanceToJson(
  ProjectFinanceDtoOutputBalance instance,
) => <String, dynamic>{
  'billed': instance.billed,
  'paid': instance.paid,
  'refunded': instance.refunded,
  'due': instance.due,
  'credit': instance.credit,
};
