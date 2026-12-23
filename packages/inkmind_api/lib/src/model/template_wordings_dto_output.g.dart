// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_wordings_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplateWordingsDtoOutput _$TemplateWordingsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplateWordingsDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['canSubmit', 'templates']);
  final val = TemplateWordingsDtoOutput(
    canSubmit: $checkedConvert('canSubmit', (v) => v as bool),
    templates: $checkedConvert(
      'templates',
      (v) => (v as List<dynamic>)
          .map(
            (e) => TemplateWordingsDtoOutputTemplatesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$TemplateWordingsDtoOutputToJson(
  TemplateWordingsDtoOutput instance,
) => <String, dynamic>{
  'canSubmit': instance.canSubmit,
  'templates': instance.templates.map((e) => e.toJson()).toList(),
};
