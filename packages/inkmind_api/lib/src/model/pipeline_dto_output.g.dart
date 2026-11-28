// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipeline_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PipelineDtoOutput _$PipelineDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PipelineDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['projects', 'leadsWithoutProject']);
      final val = PipelineDtoOutput(
        projects: $checkedConvert(
          'projects',
          (v) => (v as List<dynamic>)
              .map(
                (e) => ActiveProjectResultDtoOutputActiveProject.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        leadsWithoutProject: $checkedConvert(
          'leadsWithoutProject',
          (v) => (v as List<dynamic>)
              .map(
                (e) => PipelineDtoOutputLeadsWithoutProjectInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PipelineDtoOutputToJson(PipelineDtoOutput instance) =>
    <String, dynamic>{
      'projects': instance.projects.map((e) => e.toJson()).toList(),
      'leadsWithoutProject': instance.leadsWithoutProject
          .map((e) => e.toJson())
          .toList(),
    };
