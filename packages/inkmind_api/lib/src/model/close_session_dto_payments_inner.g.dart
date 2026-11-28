// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'close_session_dto_payments_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CloseSessionDtoPaymentsInner _$CloseSessionDtoPaymentsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CloseSessionDtoPaymentsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['method', 'amount']);
  final val = CloseSessionDtoPaymentsInner(
    method: $checkedConvert(
      'method',
      (v) => $enumDecode(
        _$CloseSessionDtoPaymentsInnerMethodEnumEnumMap,
        v,
        unknownValue:
            CloseSessionDtoPaymentsInnerMethodEnum.unknownDefaultOpenApi,
      ),
    ),
    amount: $checkedConvert('amount', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$CloseSessionDtoPaymentsInnerToJson(
  CloseSessionDtoPaymentsInner instance,
) => <String, dynamic>{
  'method': _$CloseSessionDtoPaymentsInnerMethodEnumEnumMap[instance.method]!,
  'amount': instance.amount,
};

const _$CloseSessionDtoPaymentsInnerMethodEnumEnumMap = {
  CloseSessionDtoPaymentsInnerMethodEnum.bit: 'bit',
  CloseSessionDtoPaymentsInnerMethodEnum.paybox: 'paybox',
  CloseSessionDtoPaymentsInnerMethodEnum.cash: 'cash',
  CloseSessionDtoPaymentsInnerMethodEnum.creditCard: 'credit_card',
  CloseSessionDtoPaymentsInnerMethodEnum.bankTransfer: 'bank_transfer',
  CloseSessionDtoPaymentsInnerMethodEnum.other: 'other',
  CloseSessionDtoPaymentsInnerMethodEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
