// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'templates_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplatesDtoOutput _$TemplatesDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TemplatesDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['templates', 'hasApprovedTemplates', 'catalog'],
      );
      final val = TemplatesDtoOutput(
        templates: $checkedConvert(
          'templates',
          (v) => (v as List<dynamic>)
              .map(
                (e) => TemplatesDtoOutputTemplatesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        hasApprovedTemplates: $checkedConvert(
          'hasApprovedTemplates',
          (v) => v as bool,
        ),
        catalog: $checkedConvert(
          'catalog',
          (v) => (v as List<dynamic>)
              .map(
                (e) => TemplatesDtoOutputCatalogInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TemplatesDtoOutputToJson(TemplatesDtoOutput instance) =>
    <String, dynamic>{
      'templates': instance.templates.map((e) => e.toJson()).toList(),
      'hasApprovedTemplates': instance.hasApprovedTemplates,
      'catalog': instance.catalog.map((e) => e.toJson()).toList(),
    };
