// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_wordings_dto_output_templates_inner_languages_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateWordingsDtoOutputTemplatesInnerLanguagesInner
_$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplateWordingsDtoOutputTemplatesInnerLanguagesInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['language', 'original', 'sent', 'wordings'],
  );
  final val = TemplateWordingsDtoOutputTemplatesInnerLanguagesInner(
    language: $checkedConvert(
      'language',
      (v) => $enumDecode(
        _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnumEnumMap,
        v,
        unknownValue:
            TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnum
                .unknownDefaultOpenApi,
      ),
    ),
    original: $checkedConvert(
      'original',
      (v) => v == null
          ? null
          : TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    sent: $checkedConvert(
      'sent',
      (v) => $enumDecode(
        _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnumEnumMap,
        v,
        unknownValue:
            TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum
                .unknownDefaultOpenApi,
      ),
    ),
    wordings: $checkedConvert(
      'wordings',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic>
_$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerToJson(
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInner instance,
) => <String, dynamic>{
  'language':
      _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnumEnumMap[instance
          .language]!,
  'original': instance.original?.toJson(),
  'sent':
      _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnumEnumMap[instance
          .sent]!,
  'wordings': instance.wordings.map((e) => e.toJson()).toList(),
};

const _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnumEnumMap =
    {
      TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnum.he:
          'he',
      TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnum.en:
          'en',
      TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnum
              .unknownDefaultOpenApi:
          'unknown_default_open_api',
    };

const _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnumEnumMap = {
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum.original:
      'original',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum.wording:
      'wording',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum.none: 'none',
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum
          .unknownDefaultOpenApi:
      'unknown_default_open_api',
};
