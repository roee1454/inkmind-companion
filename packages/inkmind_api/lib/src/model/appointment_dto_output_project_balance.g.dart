// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_dto_output_project_balance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentDtoOutputProjectBalance _$AppointmentDtoOutputProjectBalanceFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentDtoOutputProjectBalance', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['billed', 'paid', 'refunded', 'due', 'credit'],
  );
  final val = AppointmentDtoOutputProjectBalance(
    billed: $checkedConvert('billed', (v) => (v as num).toInt()),
    paid: $checkedConvert('paid', (v) => (v as num).toInt()),
    refunded: $checkedConvert('refunded', (v) => (v as num).toInt()),
    due: $checkedConvert('due', (v) => (v as num).toInt()),
    credit: $checkedConvert('credit', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AppointmentDtoOutputProjectBalanceToJson(
  AppointmentDtoOutputProjectBalance instance,
) => <String, dynamic>{
  'billed': instance.billed,
  'paid': instance.paid,
  'refunded': instance.refunded,
  'due': instance.due,
  'credit': instance.credit,
};
