// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_wording_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateWordingDtoOutput _$TemplateWordingDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplateWordingDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'templateKey',
      'language',
      'body',
      'state',
      'inUse',
      'reason',
      'submittedAt',
      'decidedAt',
      'submittedByName',
    ],
  );
  final val = TemplateWordingDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    templateKey: $checkedConvert('templateKey', (v) => v as String),
    language: $checkedConvert(
      'language',
      (v) => $enumDecode(
        _$TemplateWordingDtoOutputLanguageEnumEnumMap,
        v,
        unknownValue:
            TemplateWordingDtoOutputLanguageEnum.unknownDefaultOpenApi,
      ),
    ),
    body: $checkedConvert('body', (v) => v as String),
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(
        _$TemplateWordingDtoOutputStateEnumEnumMap,
        v,
        unknownValue: TemplateWordingDtoOutputStateEnum.unknownDefaultOpenApi,
      ),
    ),
    inUse: $checkedConvert('inUse', (v) => v as bool),
    reason: $checkedConvert('reason', (v) => v as String?),
    submittedAt: $checkedConvert(
      'submittedAt',
      (v) => DateTime.parse(v as String),
    ),
    decidedAt: $checkedConvert(
      'decidedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    submittedByName: $checkedConvert('submittedByName', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$TemplateWordingDtoOutputToJson(
  TemplateWordingDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'templateKey': instance.templateKey,
  'language': _$TemplateWordingDtoOutputLanguageEnumEnumMap[instance.language]!,
  'body': instance.body,
  'state': _$TemplateWordingDtoOutputStateEnumEnumMap[instance.state]!,
  'inUse': instance.inUse,
  'reason': instance.reason,
  'submittedAt': instance.submittedAt.toIso8601String(),
  'decidedAt': instance.decidedAt?.toIso8601String(),
  'submittedByName': instance.submittedByName,
};

const _$TemplateWordingDtoOutputLanguageEnumEnumMap = {
  TemplateWordingDtoOutputLanguageEnum.he: 'he',
  TemplateWordingDtoOutputLanguageEnum.en: 'en',
  TemplateWordingDtoOutputLanguageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$TemplateWordingDtoOutputStateEnumEnumMap = {
  TemplateWordingDtoOutputStateEnum.waiting: 'waiting',
  TemplateWordingDtoOutputStateEnum.approved: 'approved',
  TemplateWordingDtoOutputStateEnum.marketing: 'marketing',
  TemplateWordingDtoOutputStateEnum.rejected: 'rejected',
  TemplateWordingDtoOutputStateEnum.stopped: 'stopped',
  TemplateWordingDtoOutputStateEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
