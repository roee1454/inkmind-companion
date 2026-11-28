// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_agent_policies_dto_output_cancellation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveAgentPoliciesDtoOutputCancellation
_$ActiveAgentPoliciesDtoOutputCancellationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ActiveAgentPoliciesDtoOutputCancellation', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['cutoffHours', 'summaryText']);
      final val = ActiveAgentPoliciesDtoOutputCancellation(
        cutoffHours: $checkedConvert('cutoffHours', (v) => (v as num).toInt()),
        summaryText: $checkedConvert('summaryText', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ActiveAgentPoliciesDtoOutputCancellationToJson(
  ActiveAgentPoliciesDtoOutputCancellation instance,
) => <String, dynamic>{
  'cutoffHours': instance.cutoffHours,
  'summaryText': instance.summaryText,
};
