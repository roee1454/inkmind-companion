// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_agent_policies_dto_output_deposit.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveAgentPoliciesDtoOutputDeposit
_$ActiveAgentPoliciesDtoOutputDepositFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ActiveAgentPoliciesDtoOutputDeposit', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'required',
          'defaultAmount',
          'hasInstructions',
          'paymentInstructions',
        ],
      );
      final val = ActiveAgentPoliciesDtoOutputDeposit(
        required_: $checkedConvert('required', (v) => v as bool),
        defaultAmount: $checkedConvert(
          'defaultAmount',
          (v) => (v as num?)?.toInt(),
        ),
        hasInstructions: $checkedConvert('hasInstructions', (v) => v as bool),
        paymentInstructions: $checkedConvert(
          'paymentInstructions',
          (v) => v as String?,
        ),
      );
      return val;
    }, fieldKeyMap: const {'required_': 'required'});

Map<String, dynamic> _$ActiveAgentPoliciesDtoOutputDepositToJson(
  ActiveAgentPoliciesDtoOutputDeposit instance,
) => <String, dynamic>{
  'required': instance.required_,
  'defaultAmount': instance.defaultAmount,
  'hasInstructions': instance.hasInstructions,
  'paymentInstructions': instance.paymentInstructions,
};
