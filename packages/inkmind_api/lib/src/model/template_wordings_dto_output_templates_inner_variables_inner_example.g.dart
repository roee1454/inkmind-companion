// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_wordings_dto_output_templates_inner_variables_inner_example.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample
_$TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExampleFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['he', 'en']);
    final val = TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample(
      he: $checkedConvert('he', (v) => v as String),
      en: $checkedConvert('en', (v) => v as String),
    );
    return val;
  },
);

Map<String, dynamic>
_$TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExampleToJson(
  TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample instance,
) => <String, dynamic>{'he': instance.he, 'en': instance.en};
