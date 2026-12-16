// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutput _$ProjectDetailsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectDetailsDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'title',
      'stage',
      'stageChangedAt',
      'lostReason',
      'lostNote',
      'quoteMin',
      'quoteMax',
      'estimatedSessions',
      'customer',
      'canManage',
      'timeline',
      'otherProjects',
      'attachable',
      'primaryStaffId',
      'reschedules',
      'files',
    ],
  );
  final val = ProjectDetailsDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    stage: $checkedConvert(
      'stage',
      (v) => $enumDecode(
        _$ProjectDetailsDtoOutputStageEnumEnumMap,
        v,
        unknownValue: ProjectDetailsDtoOutputStageEnum.unknownDefaultOpenApi,
      ),
    ),
    stageChangedAt: $checkedConvert(
      'stageChangedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lostReason: $checkedConvert(
      'lostReason',
      (v) => $enumDecodeNullable(
        _$ProjectDetailsDtoOutputLostReasonEnumEnumMap,
        v,
        unknownValue:
            ProjectDetailsDtoOutputLostReasonEnum.unknownDefaultOpenApi,
      ),
    ),
    lostNote: $checkedConvert('lostNote', (v) => v as String?),
    quoteMin: $checkedConvert('quoteMin', (v) => (v as num?)?.toInt()),
    quoteMax: $checkedConvert('quoteMax', (v) => (v as num?)?.toInt()),
    estimatedSessions: $checkedConvert(
      'estimatedSessions',
      (v) => (v as num?)?.toInt(),
    ),
    customer: $checkedConvert(
      'customer',
      (v) =>
          ProjectDetailsDtoOutputCustomer.fromJson(v as Map<String, dynamic>),
    ),
    canManage: $checkedConvert('canManage', (v) => v as bool),
    timeline: $checkedConvert(
      'timeline',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProjectDetailsDtoOutputTimelineInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    otherProjects: $checkedConvert(
      'otherProjects',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProjectDetailsDtoOutputOtherProjectsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    attachable: $checkedConvert(
      'attachable',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProjectDetailsDtoOutputAttachableInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    primaryStaffId: $checkedConvert('primaryStaffId', (v) => v as String?),
    reschedules: $checkedConvert(
      'reschedules',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProjectDetailsDtoOutputReschedulesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    files: $checkedConvert(
      'files',
      (v) => ProjectDetailsDtoOutputFiles.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProjectDetailsDtoOutputToJson(
  ProjectDetailsDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'stage': _$ProjectDetailsDtoOutputStageEnumEnumMap[instance.stage]!,
  'stageChangedAt': instance.stageChangedAt?.toIso8601String(),
  'lostReason':
      _$ProjectDetailsDtoOutputLostReasonEnumEnumMap[instance.lostReason],
  'lostNote': instance.lostNote,
  'quoteMin': instance.quoteMin,
  'quoteMax': instance.quoteMax,
  'estimatedSessions': instance.estimatedSessions,
  'customer': instance.customer.toJson(),
  'canManage': instance.canManage,
  'timeline': instance.timeline.map((e) => e.toJson()).toList(),
  'otherProjects': instance.otherProjects.map((e) => e.toJson()).toList(),
  'attachable': instance.attachable.map((e) => e.toJson()).toList(),
  'primaryStaffId': instance.primaryStaffId,
  'reschedules': instance.reschedules.map((e) => e.toJson()).toList(),
  'files': instance.files.toJson(),
};

const _$ProjectDetailsDtoOutputStageEnumEnumMap = {
  ProjectDetailsDtoOutputStageEnum.inquiry: 'inquiry',
  ProjectDetailsDtoOutputStageEnum.consultationScheduled:
      'consultation_scheduled',
  ProjectDetailsDtoOutputStageEnum.consultationDone: 'consultation_done',
  ProjectDetailsDtoOutputStageEnum.quoted: 'quoted',
  ProjectDetailsDtoOutputStageEnum.booked: 'booked',
  ProjectDetailsDtoOutputStageEnum.inProgress: 'in_progress',
  ProjectDetailsDtoOutputStageEnum.completed: 'completed',
  ProjectDetailsDtoOutputStageEnum.lost: 'lost',
  ProjectDetailsDtoOutputStageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectDetailsDtoOutputLostReasonEnumEnumMap = {
  ProjectDetailsDtoOutputLostReasonEnum.price: 'price',
  ProjectDetailsDtoOutputLostReasonEnum.noResponse: 'no_response',
  ProjectDetailsDtoOutputLostReasonEnum.choseOtherStudio: 'chose_other_studio',
  ProjectDetailsDtoOutputLostReasonEnum.customerCancelled: 'customer_cancelled',
  ProjectDetailsDtoOutputLostReasonEnum.noShow: 'no_show',
  ProjectDetailsDtoOutputLostReasonEnum.other: 'other',
  ProjectDetailsDtoOutputLostReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
