// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipeline_dto_output_leads_without_project_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PipelineDtoOutputLeadsWithoutProjectInner
_$PipelineDtoOutputLeadsWithoutProjectInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PipelineDtoOutputLeadsWithoutProjectInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'customerId',
      'name',
      'phone',
      'source',
      'conversationId',
      'updatedAt',
    ],
  );
  final val = PipelineDtoOutputLeadsWithoutProjectInner(
    customerId: $checkedConvert('customerId', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String?),
    phone: $checkedConvert('phone', (v) => v as String),
    source_: $checkedConvert('source', (v) => v as String?),
    conversationId: $checkedConvert('conversationId', (v) => v as String?),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$PipelineDtoOutputLeadsWithoutProjectInnerToJson(
  PipelineDtoOutputLeadsWithoutProjectInner instance,
) => <String, dynamic>{
  'customerId': instance.customerId,
  'name': instance.name,
  'phone': instance.phone,
  'source': instance.source_,
  'conversationId': instance.conversationId,
  'updatedAt': instance.updatedAt.toIso8601String(),
};
