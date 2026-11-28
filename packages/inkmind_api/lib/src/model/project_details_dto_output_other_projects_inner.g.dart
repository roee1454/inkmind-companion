// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output_other_projects_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutputOtherProjectsInner
_$ProjectDetailsDtoOutputOtherProjectsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectDetailsDtoOutputOtherProjectsInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['id', 'title', 'stage']);
  final val = ProjectDetailsDtoOutputOtherProjectsInner(
    id: $checkedConvert('id', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    stage: $checkedConvert(
      'stage',
      (v) => $enumDecode(
        _$ProjectDetailsDtoOutputOtherProjectsInnerStageEnumEnumMap,
        v,
        unknownValue: ProjectDetailsDtoOutputOtherProjectsInnerStageEnum
            .unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProjectDetailsDtoOutputOtherProjectsInnerToJson(
  ProjectDetailsDtoOutputOtherProjectsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'stage':
      _$ProjectDetailsDtoOutputOtherProjectsInnerStageEnumEnumMap[instance
          .stage]!,
};

const _$ProjectDetailsDtoOutputOtherProjectsInnerStageEnumEnumMap = {
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.inquiry: 'inquiry',
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.consultationScheduled:
      'consultation_scheduled',
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.consultationDone:
      'consultation_done',
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.quoted: 'quoted',
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.booked: 'booked',
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.inProgress: 'in_progress',
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.completed: 'completed',
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.lost: 'lost',
  ProjectDetailsDtoOutputOtherProjectsInnerStageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
