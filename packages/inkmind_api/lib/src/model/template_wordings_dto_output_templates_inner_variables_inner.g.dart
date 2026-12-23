// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_wordings_dto_output_templates_inner_variables_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateWordingsDtoOutputTemplatesInnerVariablesInner
_$TemplateWordingsDtoOutputTemplatesInnerVariablesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'TemplateWordingsDtoOutputTemplatesInnerVariablesInner',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['key', 'label', 'example']);
    final val = TemplateWordingsDtoOutputTemplatesInnerVariablesInner(
      key: $checkedConvert('key', (v) => v as String),
      label: $checkedConvert('label', (v) => v as String),
      example: $checkedConvert(
        'example',
        (v) =>
            TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample.fromJson(
              v as Map<String, dynamic>,
            ),
      ),
    );
    return val;
  },
);

Map<String, dynamic>
_$TemplateWordingsDtoOutputTemplatesInnerVariablesInnerToJson(
  TemplateWordingsDtoOutputTemplatesInnerVariablesInner instance,
) => <String, dynamic>{
  'key': instance.key,
  'label': instance.label,
  'example': instance.example.toJson(),
};
