// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'templates_dto_output_templates_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplatesDtoOutputTemplatesInner _$TemplatesDtoOutputTemplatesInnerFromJson(
  Map<String, dynamic> json,
) =>
    $checkedCreate('TemplatesDtoOutputTemplatesInner', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'key',
          'custom',
          'displayName',
          'description',
          'language',
          'category',
          'status',
          'step',
          'bodyText',
          'params',
        ],
      );
      final val = TemplatesDtoOutputTemplatesInner(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        key: $checkedConvert('key', (v) => v as String),
        custom: $checkedConvert('custom', (v) => v as bool),
        displayName: $checkedConvert('displayName', (v) => v as String),
        description: $checkedConvert('description', (v) => v as String),
        language: $checkedConvert('language', (v) => v as String),
        category: $checkedConvert('category', (v) => v as String),
        status: $checkedConvert('status', (v) => v as String),
        step: $checkedConvert('step', (v) => (v as num?)?.toInt()),
        bodyText: $checkedConvert('bodyText', (v) => v as String),
        params: $checkedConvert(
          'params',
          (v) => (v as List<dynamic>)
              .map(
                (e) => TemplatesDtoOutputTemplatesInnerParamsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TemplatesDtoOutputTemplatesInnerToJson(
  TemplatesDtoOutputTemplatesInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'key': instance.key,
  'custom': instance.custom,
  'displayName': instance.displayName,
  'description': instance.description,
  'language': instance.language,
  'category': instance.category,
  'status': instance.status,
  'step': instance.step,
  'bodyText': instance.bodyText,
  'params': instance.params.map((e) => e.toJson()).toList(),
};
