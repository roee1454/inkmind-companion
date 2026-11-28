// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output_timeline_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutputTimelineInner
_$ProjectDetailsDtoOutputTimelineInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectDetailsDtoOutputTimelineInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'kind',
      'status',
      'startTime',
      'projectPosition',
    ],
  );
  final val = ProjectDetailsDtoOutputTimelineInner(
    id: $checkedConvert('id', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$ProjectDetailsDtoOutputTimelineInnerKindEnumEnumMap,
        v,
        unknownValue:
            ProjectDetailsDtoOutputTimelineInnerKindEnum.unknownDefaultOpenApi,
      ),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$ProjectDetailsDtoOutputTimelineInnerStatusEnumEnumMap,
        v,
        unknownValue: ProjectDetailsDtoOutputTimelineInnerStatusEnum
            .unknownDefaultOpenApi,
      ),
    ),
    startTime: $checkedConvert('startTime', (v) => DateTime.parse(v as String)),
    projectPosition: $checkedConvert(
      'projectPosition',
      (v) => v == null
          ? null
          : AppointmentDtoOutputProjectPosition.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProjectDetailsDtoOutputTimelineInnerToJson(
  ProjectDetailsDtoOutputTimelineInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': _$ProjectDetailsDtoOutputTimelineInnerKindEnumEnumMap[instance.kind]!,
  'status':
      _$ProjectDetailsDtoOutputTimelineInnerStatusEnumEnumMap[instance.status]!,
  'startTime': instance.startTime.toIso8601String(),
  'projectPosition': instance.projectPosition?.toJson(),
};

const _$ProjectDetailsDtoOutputTimelineInnerKindEnumEnumMap = {
  ProjectDetailsDtoOutputTimelineInnerKindEnum.consultation: 'consultation',
  ProjectDetailsDtoOutputTimelineInnerKindEnum.session: 'session',
  ProjectDetailsDtoOutputTimelineInnerKindEnum.touchUp: 'touch_up',
  ProjectDetailsDtoOutputTimelineInnerKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectDetailsDtoOutputTimelineInnerStatusEnumEnumMap = {
  ProjectDetailsDtoOutputTimelineInnerStatusEnum.pending: 'pending',
  ProjectDetailsDtoOutputTimelineInnerStatusEnum.confirmed: 'confirmed',
  ProjectDetailsDtoOutputTimelineInnerStatusEnum.cancelled: 'cancelled',
  ProjectDetailsDtoOutputTimelineInnerStatusEnum.completed: 'completed',
  ProjectDetailsDtoOutputTimelineInnerStatusEnum.noShow: 'no_show',
  ProjectDetailsDtoOutputTimelineInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
