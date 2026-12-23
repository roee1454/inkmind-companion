// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_moved_to_artist_dto_output_project.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectMovedToArtistDtoOutputProject
_$ProjectMovedToArtistDtoOutputProjectFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectMovedToArtistDtoOutputProject', json, (
  $checkedConvert,
) {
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
  final val = ProjectMovedToArtistDtoOutputProject(
    id: $checkedConvert('id', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    stage: $checkedConvert(
      'stage',
      (v) => $enumDecode(
        _$ProjectMovedToArtistDtoOutputProjectStageEnumEnumMap,
        v,
        unknownValue:
            ProjectMovedToArtistDtoOutputProjectStageEnum.unknownDefaultOpenApi,
      ),
    ),
    stageChangedAt: $checkedConvert(
      'stageChangedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lostReason: $checkedConvert(
      'lostReason',
      (v) => $enumDecodeNullable(
        _$ProjectMovedToArtistDtoOutputProjectLostReasonEnumEnumMap,
        v,
        unknownValue: ProjectMovedToArtistDtoOutputProjectLostReasonEnum
            .unknownDefaultOpenApi,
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

Map<String, dynamic> _$ProjectMovedToArtistDtoOutputProjectToJson(
  ProjectMovedToArtistDtoOutputProject instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'stage':
      _$ProjectMovedToArtistDtoOutputProjectStageEnumEnumMap[instance.stage]!,
  'stageChangedAt': instance.stageChangedAt?.toIso8601String(),
  'lostReason':
      _$ProjectMovedToArtistDtoOutputProjectLostReasonEnumEnumMap[instance
          .lostReason],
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

const _$ProjectMovedToArtistDtoOutputProjectStageEnumEnumMap = {
  ProjectMovedToArtistDtoOutputProjectStageEnum.inquiry: 'inquiry',
  ProjectMovedToArtistDtoOutputProjectStageEnum.consultationScheduled:
      'consultation_scheduled',
  ProjectMovedToArtistDtoOutputProjectStageEnum.consultationDone:
      'consultation_done',
  ProjectMovedToArtistDtoOutputProjectStageEnum.quoted: 'quoted',
  ProjectMovedToArtistDtoOutputProjectStageEnum.booked: 'booked',
  ProjectMovedToArtistDtoOutputProjectStageEnum.inProgress: 'in_progress',
  ProjectMovedToArtistDtoOutputProjectStageEnum.completed: 'completed',
  ProjectMovedToArtistDtoOutputProjectStageEnum.lost: 'lost',
  ProjectMovedToArtistDtoOutputProjectStageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectMovedToArtistDtoOutputProjectLostReasonEnumEnumMap = {
  ProjectMovedToArtistDtoOutputProjectLostReasonEnum.price: 'price',
  ProjectMovedToArtistDtoOutputProjectLostReasonEnum.noResponse: 'no_response',
  ProjectMovedToArtistDtoOutputProjectLostReasonEnum.choseOtherStudio:
      'chose_other_studio',
  ProjectMovedToArtistDtoOutputProjectLostReasonEnum.customerCancelled:
      'customer_cancelled',
  ProjectMovedToArtistDtoOutputProjectLostReasonEnum.noShow: 'no_show',
  ProjectMovedToArtistDtoOutputProjectLostReasonEnum.other: 'other',
  ProjectMovedToArtistDtoOutputProjectLostReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
