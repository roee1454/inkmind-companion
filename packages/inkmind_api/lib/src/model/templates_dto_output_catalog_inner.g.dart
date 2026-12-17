// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'templates_dto_output_catalog_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TemplatesDtoOutputCatalogInner _$TemplatesDtoOutputCatalogInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TemplatesDtoOutputCatalogInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'name',
      'displayName',
      'description',
      'step',
      'approvedLanguages',
    ],
  );
  final val = TemplatesDtoOutputCatalogInner(
    name: $checkedConvert('name', (v) => v as String),
    displayName: $checkedConvert('displayName', (v) => v as String),
    description: $checkedConvert('description', (v) => v as String),
    step: $checkedConvert('step', (v) => (v as num?)?.toInt()),
    approvedLanguages: $checkedConvert(
      'approvedLanguages',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$TemplatesDtoOutputCatalogInnerToJson(
  TemplatesDtoOutputCatalogInner instance,
) => <String, dynamic>{
  'name': instance.name,
  'displayName': instance.displayName,
  'description': instance.description,
  'step': instance.step,
  'approvedLanguages': instance.approvedLanguages,
};
