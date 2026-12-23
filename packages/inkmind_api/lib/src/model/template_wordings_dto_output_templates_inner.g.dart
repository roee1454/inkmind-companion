// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_wordings_dto_output_templates_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateWordingsDtoOutputTemplatesInner
_$TemplateWordingsDtoOutputTemplatesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplateWordingsDtoOutputTemplatesInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'key',
      'label',
      'description',
      'step',
      'variables',
      'languages',
    ],
  );
  final val = TemplateWordingsDtoOutputTemplatesInner(
    key: $checkedConvert('key', (v) => v as String),
    label: $checkedConvert('label', (v) => v as String),
    description: $checkedConvert('description', (v) => v as String),
    step: $checkedConvert('step', (v) => (v as num?)?.toInt()),
    variables: $checkedConvert(
      'variables',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                TemplateWordingsDtoOutputTemplatesInnerVariablesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
          )
          .toList(),
    ),
    languages: $checkedConvert(
      'languages',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                TemplateWordingsDtoOutputTemplatesInnerLanguagesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$TemplateWordingsDtoOutputTemplatesInnerToJson(
  TemplateWordingsDtoOutputTemplatesInner instance,
) => <String, dynamic>{
  'key': instance.key,
  'label': instance.label,
  'description': instance.description,
  'step': instance.step,
  'variables': instance.variables.map((e) => e.toJson()).toList(),
  'languages': instance.languages.map((e) => e.toJson()).toList(),
};
