// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_project_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateProjectDto _$UpdateProjectDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateProjectDto', json, ($checkedConvert) {
      final val = UpdateProjectDto(
        title: $checkedConvert('title', (v) => v as String?),
        quoteMin: $checkedConvert('quoteMin', (v) => (v as num?)?.toInt()),
        quoteMax: $checkedConvert('quoteMax', (v) => (v as num?)?.toInt()),
        estimatedSessions: $checkedConvert(
          'estimatedSessions',
          (v) => (v as num?)?.toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpdateProjectDtoToJson(UpdateProjectDto instance) =>
    <String, dynamic>{
      'title': ?instance.title,
      'quoteMin': ?instance.quoteMin,
      'quoteMax': ?instance.quoteMax,
      'estimatedSessions': ?instance.estimatedSessions,
    };
