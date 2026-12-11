// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_project_result_dto_output_active_project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveProjectResultDtoOutputActiveProject
_$ActiveProjectResultDtoOutputActiveProjectFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ActiveProjectResultDtoOutputActiveProject', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'projectId',
      'title',
      'stage',
      'stageChangedAt',
      'customerId',
      'customerName',
      'customerPhone',
      'source',
      'conversationId',
      'staffId',
      'staffName',
      'quoteMin',
      'quoteMax',
      'nextAppointmentAt',
      'awaitingClose',
      'sessionsDone',
      'estimatedSessions',
      'lastSessionAt',
      'lostReason',
      'lostNote',
      'due',
      'credit',
    ],
  );
  final val = ActiveProjectResultDtoOutputActiveProject(
    projectId: $checkedConvert('projectId', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    stage: $checkedConvert(
      'stage',
      (v) => $enumDecode(
        _$ActiveProjectResultDtoOutputActiveProjectStageEnumEnumMap,
        v,
        unknownValue: ActiveProjectResultDtoOutputActiveProjectStageEnum
            .unknownDefaultOpenApi,
      ),
    ),
    stageChangedAt: $checkedConvert(
      'stageChangedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    customerId: $checkedConvert('customerId', (v) => v as String),
    customerName: $checkedConvert('customerName', (v) => v as String?),
    customerPhone: $checkedConvert('customerPhone', (v) => v as String),
    source_: $checkedConvert('source', (v) => v as String?),
    conversationId: $checkedConvert('conversationId', (v) => v as String?),
    staffId: $checkedConvert('staffId', (v) => v as String?),
    staffName: $checkedConvert('staffName', (v) => v as String?),
    quoteMin: $checkedConvert('quoteMin', (v) => (v as num?)?.toInt()),
    quoteMax: $checkedConvert('quoteMax', (v) => (v as num?)?.toInt()),
    nextAppointmentAt: $checkedConvert(
      'nextAppointmentAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    awaitingClose: $checkedConvert(
      'awaitingClose',
      (v) => v == null
          ? null
          : ActiveProjectResultDtoOutputActiveProjectAwaitingClose.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    sessionsDone: $checkedConvert('sessionsDone', (v) => (v as num).toInt()),
    estimatedSessions: $checkedConvert(
      'estimatedSessions',
      (v) => (v as num?)?.toInt(),
    ),
    lastSessionAt: $checkedConvert(
      'lastSessionAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lostReason: $checkedConvert(
      'lostReason',
      (v) => $enumDecodeNullable(
        _$ActiveProjectResultDtoOutputActiveProjectLostReasonEnumEnumMap,
        v,
        unknownValue: ActiveProjectResultDtoOutputActiveProjectLostReasonEnum
            .unknownDefaultOpenApi,
      ),
    ),
    lostNote: $checkedConvert('lostNote', (v) => v as String?),
    due: $checkedConvert('due', (v) => (v as num).toInt()),
    credit: $checkedConvert('credit', (v) => (v as num).toInt()),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$ActiveProjectResultDtoOutputActiveProjectToJson(
  ActiveProjectResultDtoOutputActiveProject instance,
) => <String, dynamic>{
  'projectId': instance.projectId,
  'title': instance.title,
  'stage':
      _$ActiveProjectResultDtoOutputActiveProjectStageEnumEnumMap[instance
          .stage]!,
  'stageChangedAt': instance.stageChangedAt?.toIso8601String(),
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'customerPhone': instance.customerPhone,
  'source': instance.source_,
  'conversationId': instance.conversationId,
  'staffId': instance.staffId,
  'staffName': instance.staffName,
  'quoteMin': instance.quoteMin,
  'quoteMax': instance.quoteMax,
  'nextAppointmentAt': instance.nextAppointmentAt?.toIso8601String(),
  'awaitingClose': instance.awaitingClose?.toJson(),
  'sessionsDone': instance.sessionsDone,
  'estimatedSessions': instance.estimatedSessions,
  'lastSessionAt': instance.lastSessionAt?.toIso8601String(),
  'lostReason':
      _$ActiveProjectResultDtoOutputActiveProjectLostReasonEnumEnumMap[instance
          .lostReason],
  'lostNote': instance.lostNote,
  'due': instance.due,
  'credit': instance.credit,
};

const _$ActiveProjectResultDtoOutputActiveProjectStageEnumEnumMap = {
  ActiveProjectResultDtoOutputActiveProjectStageEnum.inquiry: 'inquiry',
  ActiveProjectResultDtoOutputActiveProjectStageEnum.consultationScheduled:
      'consultation_scheduled',
  ActiveProjectResultDtoOutputActiveProjectStageEnum.consultationDone:
      'consultation_done',
  ActiveProjectResultDtoOutputActiveProjectStageEnum.quoted: 'quoted',
  ActiveProjectResultDtoOutputActiveProjectStageEnum.booked: 'booked',
  ActiveProjectResultDtoOutputActiveProjectStageEnum.inProgress: 'in_progress',
  ActiveProjectResultDtoOutputActiveProjectStageEnum.completed: 'completed',
  ActiveProjectResultDtoOutputActiveProjectStageEnum.lost: 'lost',
  ActiveProjectResultDtoOutputActiveProjectStageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ActiveProjectResultDtoOutputActiveProjectLostReasonEnumEnumMap = {
  ActiveProjectResultDtoOutputActiveProjectLostReasonEnum.price: 'price',
  ActiveProjectResultDtoOutputActiveProjectLostReasonEnum.noResponse:
      'no_response',
  ActiveProjectResultDtoOutputActiveProjectLostReasonEnum.choseOtherStudio:
      'chose_other_studio',
  ActiveProjectResultDtoOutputActiveProjectLostReasonEnum.customerCancelled:
      'customer_cancelled',
  ActiveProjectResultDtoOutputActiveProjectLostReasonEnum.noShow: 'no_show',
  ActiveProjectResultDtoOutputActiveProjectLostReasonEnum.other: 'other',
  ActiveProjectResultDtoOutputActiveProjectLostReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
