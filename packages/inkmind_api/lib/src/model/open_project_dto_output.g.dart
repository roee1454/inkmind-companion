// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_project_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpenProjectDtoOutput _$OpenProjectDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OpenProjectDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'title', 'stage']);
  final val = OpenProjectDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    stage: $checkedConvert(
      'stage',
      (v) => $enumDecode(
        _$OpenProjectDtoOutputStageEnumEnumMap,
        v,
        unknownValue: OpenProjectDtoOutputStageEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$OpenProjectDtoOutputToJson(
  OpenProjectDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'stage': _$OpenProjectDtoOutputStageEnumEnumMap[instance.stage]!,
};

const _$OpenProjectDtoOutputStageEnumEnumMap = {
  OpenProjectDtoOutputStageEnum.inquiry: 'inquiry',
  OpenProjectDtoOutputStageEnum.consultationScheduled: 'consultation_scheduled',
  OpenProjectDtoOutputStageEnum.consultationDone: 'consultation_done',
  OpenProjectDtoOutputStageEnum.quoted: 'quoted',
  OpenProjectDtoOutputStageEnum.booked: 'booked',
  OpenProjectDtoOutputStageEnum.inProgress: 'in_progress',
  OpenProjectDtoOutputStageEnum.completed: 'completed',
  OpenProjectDtoOutputStageEnum.lost: 'lost',
  OpenProjectDtoOutputStageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
