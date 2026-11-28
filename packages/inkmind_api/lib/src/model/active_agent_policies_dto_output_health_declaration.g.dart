// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_agent_policies_dto_output_health_declaration.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveAgentPoliciesDtoOutputHealthDeclaration
_$ActiveAgentPoliciesDtoOutputHealthDeclarationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ActiveAgentPoliciesDtoOutputHealthDeclaration', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'formUrl',
      'validityMonths',
      'validityText',
      'isConfigured',
    ],
  );
  final val = ActiveAgentPoliciesDtoOutputHealthDeclaration(
    formUrl: $checkedConvert('formUrl', (v) => v as String?),
    validityMonths: $checkedConvert(
      'validityMonths',
      (v) => (v as num).toInt(),
    ),
    validityText: $checkedConvert('validityText', (v) => v as String),
    isConfigured: $checkedConvert('isConfigured', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ActiveAgentPoliciesDtoOutputHealthDeclarationToJson(
  ActiveAgentPoliciesDtoOutputHealthDeclaration instance,
) => <String, dynamic>{
  'formUrl': instance.formUrl,
  'validityMonths': instance.validityMonths,
  'validityText': instance.validityText,
  'isConfigured': instance.isConfigured,
};
