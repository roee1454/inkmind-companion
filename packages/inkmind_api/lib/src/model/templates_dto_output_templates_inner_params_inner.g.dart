// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'templates_dto_output_templates_inner_params_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplatesDtoOutputTemplatesInnerParamsInner
_$TemplatesDtoOutputTemplatesInnerParamsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplatesDtoOutputTemplatesInnerParamsInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['index', 'label', 'placeholder']);
  final val = TemplatesDtoOutputTemplatesInnerParamsInner(
    index: $checkedConvert('index', (v) => (v as num).toInt()),
    label: $checkedConvert('label', (v) => v as String),
    placeholder: $checkedConvert('placeholder', (v) => v as String),
    example: $checkedConvert('example', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$TemplatesDtoOutputTemplatesInnerParamsInnerToJson(
  TemplatesDtoOutputTemplatesInnerParamsInner instance,
) => <String, dynamic>{
  'index': instance.index,
  'label': instance.label,
  'placeholder': instance.placeholder,
  'example': ?instance.example,
};
