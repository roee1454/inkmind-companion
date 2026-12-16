// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output_files_inspiration_inner_payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutputFilesInspirationInnerPayment
_$ProjectDetailsDtoOutputFilesInspirationInnerPaymentFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ProjectDetailsDtoOutputFilesInspirationInnerPayment',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['kind', 'status', 'amount']);
    final val = ProjectDetailsDtoOutputFilesInspirationInnerPayment(
      kind: $checkedConvert(
        'kind',
        (v) => $enumDecode(
          _$ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnumEnumMap,
          v,
          unknownValue:
              ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum
                  .unknownDefaultOpenApi,
        ),
      ),
      status: $checkedConvert(
        'status',
        (v) => $enumDecode(
          _$ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnumEnumMap,
          v,
          unknownValue:
              ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum
                  .unknownDefaultOpenApi,
        ),
      ),
      amount: $checkedConvert('amount', (v) => (v as num).toInt()),
    );
    return val;
  },
);

Map<String, dynamic>
_$ProjectDetailsDtoOutputFilesInspirationInnerPaymentToJson(
  ProjectDetailsDtoOutputFilesInspirationInnerPayment instance,
) => <String, dynamic>{
  'kind':
      _$ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnumEnumMap[instance
          .kind]!,
  'status':
      _$ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnumEnumMap[instance
          .status]!,
  'amount': instance.amount,
};

const _$ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnumEnumMap = {
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum.deposit:
      'deposit',
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum.payment:
      'payment',
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum.refund: 'refund',
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentKindEnum
          .unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnumEnumMap = {
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum
          .pendingVerification:
      'pending_verification',
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum.verified:
      'verified',
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum.rejected:
      'rejected',
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum.voided:
      'voided',
  ProjectDetailsDtoOutputFilesInspirationInnerPaymentStatusEnum
          .unknownDefaultOpenApi:
      'unknown_default_open_api',
};
