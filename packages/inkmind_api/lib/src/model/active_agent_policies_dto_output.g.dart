// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_agent_policies_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveAgentPoliciesDtoOutput _$ActiveAgentPoliciesDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ActiveAgentPoliciesDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'studioName',
      'healthDeclaration',
      'cancellation',
      'deposit',
      'reviewLink',
      'ironRules',
    ],
  );
  final val = ActiveAgentPoliciesDtoOutput(
    studioName: $checkedConvert('studioName', (v) => v as String),
    healthDeclaration: $checkedConvert(
      'healthDeclaration',
      (v) => ActiveAgentPoliciesDtoOutputHealthDeclaration.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
    cancellation: $checkedConvert(
      'cancellation',
      (v) => ActiveAgentPoliciesDtoOutputCancellation.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
    deposit: $checkedConvert(
      'deposit',
      (v) => ActiveAgentPoliciesDtoOutputDeposit.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
    reviewLink: $checkedConvert('reviewLink', (v) => v as String?),
    ironRules: $checkedConvert(
      'ironRules',
      (v) => ActiveAgentPoliciesDtoOutputIronRules.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ActiveAgentPoliciesDtoOutputToJson(
  ActiveAgentPoliciesDtoOutput instance,
) => <String, dynamic>{
  'studioName': instance.studioName,
  'healthDeclaration': instance.healthDeclaration.toJson(),
  'cancellation': instance.cancellation.toJson(),
  'deposit': instance.deposit.toJson(),
  'reviewLink': instance.reviewLink,
  'ironRules': instance.ironRules.toJson(),
};
