// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_overview_dto_output_totals.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerOverviewDtoOutputTotals _$CustomerOverviewDtoOutputTotalsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerOverviewDtoOutputTotals', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['paid', 'due', 'credit', 'awaitingVerification'],
  );
  final val = CustomerOverviewDtoOutputTotals(
    paid: $checkedConvert('paid', (v) => (v as num).toInt()),
    due: $checkedConvert('due', (v) => (v as num).toInt()),
    credit: $checkedConvert('credit', (v) => (v as num).toInt()),
    awaitingVerification: $checkedConvert(
      'awaitingVerification',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerOverviewDtoOutputTotalsToJson(
  CustomerOverviewDtoOutputTotals instance,
) => <String, dynamic>{
  'paid': instance.paid,
  'due': instance.due,
  'credit': instance.credit,
  'awaitingVerification': instance.awaitingVerification,
};
