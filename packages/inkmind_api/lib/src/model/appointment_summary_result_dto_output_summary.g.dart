// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_summary_result_dto_output_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentSummaryResultDtoOutputSummary
_$AppointmentSummaryResultDtoOutputSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentSummaryResultDtoOutputSummary', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'status',
      'type',
      'tattooDescription',
      'staffName',
      'date',
      'timeSlot',
      'durationMinutes',
      'priceMinIls',
      'priceMaxIls',
      'depositAmount',
      'depositPaid',
      'slotConfirmed',
      'healthDeclarationSigned',
      'healthDeclarationDate',
      'healthDeclarationFileUrl',
      'medicalNotes',
      'healthDeclarationAnswers',
      'allergies',
      'paymentReceiptUrl',
      'referenceImages',
      'createdAt',
    ],
  );
  final val = AppointmentSummaryResultDtoOutputSummary(
    id: $checkedConvert('id', (v) => v as String),
    status: $checkedConvert('status', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$AppointmentSummaryResultDtoOutputSummaryTypeEnumEnumMap,
        v,
        unknownValue: AppointmentSummaryResultDtoOutputSummaryTypeEnum
            .unknownDefaultOpenApi,
      ),
    ),
    tattooDescription: $checkedConvert('tattooDescription', (v) => v as String),
    staffName: $checkedConvert('staffName', (v) => v as String?),
    date: $checkedConvert('date', (v) => v as String),
    timeSlot: $checkedConvert('timeSlot', (v) => v as String),
    durationMinutes: $checkedConvert(
      'durationMinutes',
      (v) => (v as num).toInt(),
    ),
    priceMinIls: $checkedConvert('priceMinIls', (v) => (v as num?)?.toInt()),
    priceMaxIls: $checkedConvert('priceMaxIls', (v) => (v as num?)?.toInt()),
    depositAmount: $checkedConvert(
      'depositAmount',
      (v) => (v as num?)?.toInt(),
    ),
    depositPaid: $checkedConvert('depositPaid', (v) => v as bool),
    slotConfirmed: $checkedConvert('slotConfirmed', (v) => v as bool),
    healthDeclarationSigned: $checkedConvert(
      'healthDeclarationSigned',
      (v) => v as bool,
    ),
    healthDeclarationDate: $checkedConvert(
      'healthDeclarationDate',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    healthDeclarationFileUrl: $checkedConvert(
      'healthDeclarationFileUrl',
      (v) => v as String?,
    ),
    medicalNotes: $checkedConvert('medicalNotes', (v) => v as String?),
    healthDeclarationAnswers: $checkedConvert(
      'healthDeclarationAnswers',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as Object)),
    ),
    allergies: $checkedConvert('allergies', (v) => v as String?),
    paymentReceiptUrl: $checkedConvert(
      'paymentReceiptUrl',
      (v) => v as String?,
    ),
    referenceImages: $checkedConvert(
      'referenceImages',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    createdAt: $checkedConvert(
      'createdAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$AppointmentSummaryResultDtoOutputSummaryToJson(
  AppointmentSummaryResultDtoOutputSummary instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': instance.status,
  'type':
      _$AppointmentSummaryResultDtoOutputSummaryTypeEnumEnumMap[instance.type]!,
  'tattooDescription': instance.tattooDescription,
  'staffName': instance.staffName,
  'date': instance.date,
  'timeSlot': instance.timeSlot,
  'durationMinutes': instance.durationMinutes,
  'priceMinIls': instance.priceMinIls,
  'priceMaxIls': instance.priceMaxIls,
  'depositAmount': instance.depositAmount,
  'depositPaid': instance.depositPaid,
  'slotConfirmed': instance.slotConfirmed,
  'healthDeclarationSigned': instance.healthDeclarationSigned,
  'healthDeclarationDate': instance.healthDeclarationDate?.toIso8601String(),
  'healthDeclarationFileUrl': instance.healthDeclarationFileUrl,
  'medicalNotes': instance.medicalNotes,
  'healthDeclarationAnswers': instance.healthDeclarationAnswers,
  'allergies': instance.allergies,
  'paymentReceiptUrl': instance.paymentReceiptUrl,
  'referenceImages': instance.referenceImages,
  'createdAt': instance.createdAt?.toIso8601String(),
};

const _$AppointmentSummaryResultDtoOutputSummaryTypeEnumEnumMap = {
  AppointmentSummaryResultDtoOutputSummaryTypeEnum.tattoo: 'tattoo',
  AppointmentSummaryResultDtoOutputSummaryTypeEnum.sketch: 'sketch',
  AppointmentSummaryResultDtoOutputSummaryTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
