// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_agent_policies_dto_output_iron_rules.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveAgentPoliciesDtoOutputIronRules
_$ActiveAgentPoliciesDtoOutputIronRulesFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ActiveAgentPoliciesDtoOutputIronRules', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['count', 'customInstructions']);
      final val = ActiveAgentPoliciesDtoOutputIronRules(
        count: $checkedConvert('count', (v) => (v as num).toInt()),
        customInstructions: $checkedConvert(
          'customInstructions',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$ActiveAgentPoliciesDtoOutputIronRulesToJson(
  ActiveAgentPoliciesDtoOutputIronRules instance,
) => <String, dynamic>{
  'count': instance.count,
  'customInstructions': instance.customInstructions,
};
