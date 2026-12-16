// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentDtoOutput _$AppointmentDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'projectId',
      'kind',
      'projectPosition',
      'projectBalance',
      'customerId',
      'chatId',
      'staffId',
      'startTime',
      'durationMinutes',
      'status',
      'createdAt',
      'leadName',
      'participant',
      'leadPhone',
      'staffName',
      'style',
      'priceMin',
      'priceMax',
      'finalPrice',
      'chargeWaived',
      'depositAmount',
      'hasDeposit',
      'slotConfirmed',
      'notes',
      'isException',
      'source',
      'referenceImages',
      'paymentReceiptUrl',
      'healthDeclarationSigned',
      'healthDeclarationDate',
      'healthDeclarationFileUrl',
      'medicalNotes',
      'healthDeclarationAnswers',
      'allergies',
      'googleSyncStatus',
      'googleEventId',
    ],
  );
  final val = AppointmentDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    projectId: $checkedConvert('projectId', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$AppointmentDtoOutputKindEnumEnumMap,
        v,
        unknownValue: AppointmentDtoOutputKindEnum.unknownDefaultOpenApi,
      ),
    ),
    projectPosition: $checkedConvert(
      'projectPosition',
      (v) => v == null
          ? null
          : AppointmentDtoOutputProjectPosition.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    projectBalance: $checkedConvert(
      'projectBalance',
      (v) => v == null
          ? null
          : AppointmentDtoOutputProjectBalance.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    customerId: $checkedConvert('customerId', (v) => v as String),
    chatId: $checkedConvert('chatId', (v) => v as String?),
    staffId: $checkedConvert('staffId', (v) => v as String?),
    startTime: $checkedConvert('startTime', (v) => DateTime.parse(v as String)),
    durationMinutes: $checkedConvert(
      'durationMinutes',
      (v) => (v as num).toInt(),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$AppointmentDtoOutputStatusEnumEnumMap,
        v,
        unknownValue: AppointmentDtoOutputStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    leadName: $checkedConvert('leadName', (v) => v as String?),
    participant: $checkedConvert('participant', (v) => v as String?),
    leadPhone: $checkedConvert('leadPhone', (v) => v as String?),
    staffName: $checkedConvert('staffName', (v) => v as String?),
    style: $checkedConvert('style', (v) => v as String?),
    priceMin: $checkedConvert('priceMin', (v) => (v as num?)?.toInt()),
    priceMax: $checkedConvert('priceMax', (v) => (v as num?)?.toInt()),
    finalPrice: $checkedConvert('finalPrice', (v) => (v as num?)?.toInt()),
    chargeWaived: $checkedConvert('chargeWaived', (v) => v as bool),
    depositAmount: $checkedConvert(
      'depositAmount',
      (v) => (v as num?)?.toInt(),
    ),
    hasDeposit: $checkedConvert('hasDeposit', (v) => v as bool),
    slotConfirmed: $checkedConvert('slotConfirmed', (v) => v as bool),
    notes: $checkedConvert('notes', (v) => v as String?),
    isException: $checkedConvert('isException', (v) => v as bool),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecodeNullable(
        _$AppointmentDtoOutputSource_EnumEnumMap,
        v,
        unknownValue: AppointmentDtoOutputSource_Enum.unknownDefaultOpenApi,
      ),
    ),
    referenceImages: $checkedConvert(
      'referenceImages',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    paymentReceiptUrl: $checkedConvert(
      'paymentReceiptUrl',
      (v) => v as String?,
    ),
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
    googleSyncStatus: $checkedConvert(
      'googleSyncStatus',
      (v) => $enumDecodeNullable(
        _$AppointmentDtoOutputGoogleSyncStatusEnumEnumMap,
        v,
        unknownValue:
            AppointmentDtoOutputGoogleSyncStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    googleEventId: $checkedConvert('googleEventId', (v) => v as String?),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$AppointmentDtoOutputToJson(
  AppointmentDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'projectId': instance.projectId,
  'kind': _$AppointmentDtoOutputKindEnumEnumMap[instance.kind]!,
  'projectPosition': instance.projectPosition?.toJson(),
  'projectBalance': instance.projectBalance?.toJson(),
  'customerId': instance.customerId,
  'chatId': instance.chatId,
  'staffId': instance.staffId,
  'startTime': instance.startTime.toIso8601String(),
  'durationMinutes': instance.durationMinutes,
  'status': _$AppointmentDtoOutputStatusEnumEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'leadName': instance.leadName,
  'participant': instance.participant,
  'leadPhone': instance.leadPhone,
  'staffName': instance.staffName,
  'style': instance.style,
  'priceMin': instance.priceMin,
  'priceMax': instance.priceMax,
  'finalPrice': instance.finalPrice,
  'chargeWaived': instance.chargeWaived,
  'depositAmount': instance.depositAmount,
  'hasDeposit': instance.hasDeposit,
  'slotConfirmed': instance.slotConfirmed,
  'notes': instance.notes,
  'isException': instance.isException,
  'source': _$AppointmentDtoOutputSource_EnumEnumMap[instance.source_],
  'referenceImages': instance.referenceImages,
  'paymentReceiptUrl': instance.paymentReceiptUrl,
  'healthDeclarationSigned': instance.healthDeclarationSigned,
  'healthDeclarationDate': instance.healthDeclarationDate?.toIso8601String(),
  'healthDeclarationFileUrl': instance.healthDeclarationFileUrl,
  'medicalNotes': instance.medicalNotes,
  'healthDeclarationAnswers': instance.healthDeclarationAnswers,
  'allergies': instance.allergies,
  'googleSyncStatus':
      _$AppointmentDtoOutputGoogleSyncStatusEnumEnumMap[instance
          .googleSyncStatus],
  'googleEventId': instance.googleEventId,
};

const _$AppointmentDtoOutputKindEnumEnumMap = {
  AppointmentDtoOutputKindEnum.consultation: 'consultation',
  AppointmentDtoOutputKindEnum.session: 'session',
  AppointmentDtoOutputKindEnum.touchUp: 'touch_up',
  AppointmentDtoOutputKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$AppointmentDtoOutputStatusEnumEnumMap = {
  AppointmentDtoOutputStatusEnum.pending: 'pending',
  AppointmentDtoOutputStatusEnum.confirmed: 'confirmed',
  AppointmentDtoOutputStatusEnum.cancelled: 'cancelled',
  AppointmentDtoOutputStatusEnum.completed: 'completed',
  AppointmentDtoOutputStatusEnum.noShow: 'no_show',
  AppointmentDtoOutputStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$AppointmentDtoOutputSource_EnumEnumMap = {
  AppointmentDtoOutputSource_Enum.aiBot: 'ai_bot',
  AppointmentDtoOutputSource_Enum.staffManual: 'staff_manual',
  AppointmentDtoOutputSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$AppointmentDtoOutputGoogleSyncStatusEnumEnumMap = {
  AppointmentDtoOutputGoogleSyncStatusEnum.synced: 'synced',
  AppointmentDtoOutputGoogleSyncStatusEnum.pending: 'pending',
  AppointmentDtoOutputGoogleSyncStatusEnum.pushFailed: 'push_failed',
  AppointmentDtoOutputGoogleSyncStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
