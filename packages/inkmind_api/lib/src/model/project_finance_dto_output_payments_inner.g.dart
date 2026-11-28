// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_finance_dto_output_payments_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectFinanceDtoOutputPaymentsInner
_$ProjectFinanceDtoOutputPaymentsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProjectFinanceDtoOutputPaymentsInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'appointmentId',
          'kind',
          'method',
          'amount',
          'status',
          'receivedAt',
        ],
      );
      final val = ProjectFinanceDtoOutputPaymentsInner(
        id: $checkedConvert('id', (v) => v as String),
        appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$ProjectFinanceDtoOutputPaymentsInnerKindEnumEnumMap,
            v,
            unknownValue: ProjectFinanceDtoOutputPaymentsInnerKindEnum
                .unknownDefaultOpenApi,
          ),
        ),
        method: $checkedConvert(
          'method',
          (v) => $enumDecode(
            _$ProjectFinanceDtoOutputPaymentsInnerMethodEnumEnumMap,
            v,
            unknownValue: ProjectFinanceDtoOutputPaymentsInnerMethodEnum
                .unknownDefaultOpenApi,
          ),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$ProjectFinanceDtoOutputPaymentsInnerStatusEnumEnumMap,
            v,
            unknownValue: ProjectFinanceDtoOutputPaymentsInnerStatusEnum
                .unknownDefaultOpenApi,
          ),
        ),
        receivedAt: $checkedConvert(
          'receivedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ProjectFinanceDtoOutputPaymentsInnerToJson(
  ProjectFinanceDtoOutputPaymentsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'appointmentId': instance.appointmentId,
  'kind': _$ProjectFinanceDtoOutputPaymentsInnerKindEnumEnumMap[instance.kind]!,
  'method':
      _$ProjectFinanceDtoOutputPaymentsInnerMethodEnumEnumMap[instance.method]!,
  'amount': instance.amount,
  'status':
      _$ProjectFinanceDtoOutputPaymentsInnerStatusEnumEnumMap[instance.status]!,
  'receivedAt': instance.receivedAt?.toIso8601String(),
};

const _$ProjectFinanceDtoOutputPaymentsInnerKindEnumEnumMap = {
  ProjectFinanceDtoOutputPaymentsInnerKindEnum.deposit: 'deposit',
  ProjectFinanceDtoOutputPaymentsInnerKindEnum.payment: 'payment',
  ProjectFinanceDtoOutputPaymentsInnerKindEnum.refund: 'refund',
  ProjectFinanceDtoOutputPaymentsInnerKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectFinanceDtoOutputPaymentsInnerMethodEnumEnumMap = {
  ProjectFinanceDtoOutputPaymentsInnerMethodEnum.bit: 'bit',
  ProjectFinanceDtoOutputPaymentsInnerMethodEnum.paybox: 'paybox',
  ProjectFinanceDtoOutputPaymentsInnerMethodEnum.cash: 'cash',
  ProjectFinanceDtoOutputPaymentsInnerMethodEnum.creditCard: 'credit_card',
  ProjectFinanceDtoOutputPaymentsInnerMethodEnum.bankTransfer: 'bank_transfer',
  ProjectFinanceDtoOutputPaymentsInnerMethodEnum.other: 'other',
  ProjectFinanceDtoOutputPaymentsInnerMethodEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectFinanceDtoOutputPaymentsInnerStatusEnumEnumMap = {
  ProjectFinanceDtoOutputPaymentsInnerStatusEnum.pendingVerification:
      'pending_verification',
  ProjectFinanceDtoOutputPaymentsInnerStatusEnum.verified: 'verified',
  ProjectFinanceDtoOutputPaymentsInnerStatusEnum.rejected: 'rejected',
  ProjectFinanceDtoOutputPaymentsInnerStatusEnum.voided: 'voided',
  ProjectFinanceDtoOutputPaymentsInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
