// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_overview_dto_output_payments_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerOverviewDtoOutputPaymentsInner
_$CustomerOverviewDtoOutputPaymentsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustomerOverviewDtoOutputPaymentsInner', json, (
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
          'createdAt',
          'projectId',
          'projectTitle',
        ],
      );
      final val = CustomerOverviewDtoOutputPaymentsInner(
        id: $checkedConvert('id', (v) => v as String),
        appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$CustomerOverviewDtoOutputPaymentsInnerKindEnumEnumMap,
            v,
            unknownValue: CustomerOverviewDtoOutputPaymentsInnerKindEnum
                .unknownDefaultOpenApi,
          ),
        ),
        method: $checkedConvert(
          'method',
          (v) => $enumDecode(
            _$CustomerOverviewDtoOutputPaymentsInnerMethodEnumEnumMap,
            v,
            unknownValue: CustomerOverviewDtoOutputPaymentsInnerMethodEnum
                .unknownDefaultOpenApi,
          ),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$CustomerOverviewDtoOutputPaymentsInnerStatusEnumEnumMap,
            v,
            unknownValue: CustomerOverviewDtoOutputPaymentsInnerStatusEnum
                .unknownDefaultOpenApi,
          ),
        ),
        receivedAt: $checkedConvert(
          'receivedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        projectId: $checkedConvert('projectId', (v) => v as String),
        projectTitle: $checkedConvert('projectTitle', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CustomerOverviewDtoOutputPaymentsInnerToJson(
  CustomerOverviewDtoOutputPaymentsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'appointmentId': instance.appointmentId,
  'kind':
      _$CustomerOverviewDtoOutputPaymentsInnerKindEnumEnumMap[instance.kind]!,
  'method':
      _$CustomerOverviewDtoOutputPaymentsInnerMethodEnumEnumMap[instance
          .method]!,
  'amount': instance.amount,
  'status':
      _$CustomerOverviewDtoOutputPaymentsInnerStatusEnumEnumMap[instance
          .status]!,
  'receivedAt': instance.receivedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'projectId': instance.projectId,
  'projectTitle': instance.projectTitle,
};

const _$CustomerOverviewDtoOutputPaymentsInnerKindEnumEnumMap = {
  CustomerOverviewDtoOutputPaymentsInnerKindEnum.deposit: 'deposit',
  CustomerOverviewDtoOutputPaymentsInnerKindEnum.payment: 'payment',
  CustomerOverviewDtoOutputPaymentsInnerKindEnum.refund: 'refund',
  CustomerOverviewDtoOutputPaymentsInnerKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CustomerOverviewDtoOutputPaymentsInnerMethodEnumEnumMap = {
  CustomerOverviewDtoOutputPaymentsInnerMethodEnum.bit: 'bit',
  CustomerOverviewDtoOutputPaymentsInnerMethodEnum.paybox: 'paybox',
  CustomerOverviewDtoOutputPaymentsInnerMethodEnum.cash: 'cash',
  CustomerOverviewDtoOutputPaymentsInnerMethodEnum.creditCard: 'credit_card',
  CustomerOverviewDtoOutputPaymentsInnerMethodEnum.bankTransfer:
      'bank_transfer',
  CustomerOverviewDtoOutputPaymentsInnerMethodEnum.other: 'other',
  CustomerOverviewDtoOutputPaymentsInnerMethodEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CustomerOverviewDtoOutputPaymentsInnerStatusEnumEnumMap = {
  CustomerOverviewDtoOutputPaymentsInnerStatusEnum.pendingVerification:
      'pending_verification',
  CustomerOverviewDtoOutputPaymentsInnerStatusEnum.verified: 'verified',
  CustomerOverviewDtoOutputPaymentsInnerStatusEnum.rejected: 'rejected',
  CustomerOverviewDtoOutputPaymentsInnerStatusEnum.voided: 'voided',
  CustomerOverviewDtoOutputPaymentsInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
