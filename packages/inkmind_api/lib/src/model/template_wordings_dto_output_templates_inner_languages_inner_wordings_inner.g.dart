// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_wordings_dto_output_templates_inner_languages_inner_wordings_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInner
_$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInner',
  json,
  ($checkedConvert) {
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
    final val = TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInner(
      id: $checkedConvert('id', (v) => v as String),
      templateKey: $checkedConvert('templateKey', (v) => v as String),
      language: $checkedConvert(
        'language',
        (v) => $enumDecode(
          _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerLanguageEnumEnumMap,
          v,
          unknownValue:
              TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerLanguageEnum
                  .unknownDefaultOpenApi,
        ),
      ),
      body: $checkedConvert('body', (v) => v as String),
      state: $checkedConvert(
        'state',
        (v) => $enumDecode(
          _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnumEnumMap,
          v,
          unknownValue:
              TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnum
                  .unknownDefaultOpenApi,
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
  },
);

Map<String, dynamic>
_$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerToJson(
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'templateKey': instance.templateKey,
  'language':
      _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerLanguageEnumEnumMap[instance
          .language]!,
  'body': instance.body,
  'state':
      _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnumEnumMap[instance
          .state]!,
  'inUse': instance.inUse,
  'reason': instance.reason,
  'submittedAt': instance.submittedAt.toIso8601String(),
  'decidedAt': instance.decidedAt?.toIso8601String(),
  'submittedByName': instance.submittedByName,
};

const _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerLanguageEnumEnumMap = {
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerLanguageEnum
          .he:
      'he',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerLanguageEnum
          .en:
      'en',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerLanguageEnum
          .unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnumEnumMap = {
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnum
          .waiting:
      'waiting',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnum
          .approved:
      'approved',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnum
          .marketing:
      'marketing',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnum
          .rejected:
      'rejected',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnum
          .stopped:
      'stopped',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInnerStateEnum
          .unknownDefaultOpenApi:
      'unknown_default_open_api',
};
