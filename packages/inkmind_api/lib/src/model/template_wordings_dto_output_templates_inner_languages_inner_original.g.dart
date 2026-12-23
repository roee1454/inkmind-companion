// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_wordings_dto_output_templates_inner_languages_inner_original.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal
_$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginalFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['body', 'approved']);
    final val = TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal(
      body: $checkedConvert('body', (v) => v as String),
      approved: $checkedConvert('approved', (v) => v as bool),
    );
    return val;
  },
);

Map<String, dynamic>
_$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginalToJson(
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal instance,
) => <String, dynamic>{'body': instance.body, 'approved': instance.approved};
