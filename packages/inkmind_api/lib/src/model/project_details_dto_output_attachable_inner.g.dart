// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output_attachable_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutputAttachableInner
_$ProjectDetailsDtoOutputAttachableInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectDetailsDtoOutputAttachableInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'kind', 'status', 'startTime', 'projectTitle'],
  );
  final val = ProjectDetailsDtoOutputAttachableInner(
    id: $checkedConvert('id', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$ProjectDetailsDtoOutputAttachableInnerKindEnumEnumMap,
        v,
        unknownValue: ProjectDetailsDtoOutputAttachableInnerKindEnum
            .unknownDefaultOpenApi,
      ),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$ProjectDetailsDtoOutputAttachableInnerStatusEnumEnumMap,
        v,
        unknownValue: ProjectDetailsDtoOutputAttachableInnerStatusEnum
            .unknownDefaultOpenApi,
      ),
    ),
    startTime: $checkedConvert('startTime', (v) => DateTime.parse(v as String)),
    projectTitle: $checkedConvert('projectTitle', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ProjectDetailsDtoOutputAttachableInnerToJson(
  ProjectDetailsDtoOutputAttachableInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind':
      _$ProjectDetailsDtoOutputAttachableInnerKindEnumEnumMap[instance.kind]!,
  'status':
      _$ProjectDetailsDtoOutputAttachableInnerStatusEnumEnumMap[instance
          .status]!,
  'startTime': instance.startTime.toIso8601String(),
  'projectTitle': instance.projectTitle,
};

const _$ProjectDetailsDtoOutputAttachableInnerKindEnumEnumMap = {
  ProjectDetailsDtoOutputAttachableInnerKindEnum.consultation: 'consultation',
  ProjectDetailsDtoOutputAttachableInnerKindEnum.session: 'session',
  ProjectDetailsDtoOutputAttachableInnerKindEnum.touchUp: 'touch_up',
  ProjectDetailsDtoOutputAttachableInnerKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ProjectDetailsDtoOutputAttachableInnerStatusEnumEnumMap = {
  ProjectDetailsDtoOutputAttachableInnerStatusEnum.pending: 'pending',
  ProjectDetailsDtoOutputAttachableInnerStatusEnum.confirmed: 'confirmed',
  ProjectDetailsDtoOutputAttachableInnerStatusEnum.cancelled: 'cancelled',
  ProjectDetailsDtoOutputAttachableInnerStatusEnum.completed: 'completed',
  ProjectDetailsDtoOutputAttachableInnerStatusEnum.noShow: 'no_show',
  ProjectDetailsDtoOutputAttachableInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
