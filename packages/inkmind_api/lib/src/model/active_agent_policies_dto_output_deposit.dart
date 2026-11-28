//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'active_agent_policies_dto_output_deposit.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveAgentPoliciesDtoOutputDeposit {
  /// Returns a new [ActiveAgentPoliciesDtoOutputDeposit] instance.
  ActiveAgentPoliciesDtoOutputDeposit({

    required  this.required_,

    required  this.defaultAmount,

    required  this.hasInstructions,

    required  this.paymentInstructions,
  });

  @JsonKey(
    
    name: r'required',
    required: true,
    includeIfNull: false,
  )


  final bool required_;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'defaultAmount',
    required: true,
    includeIfNull: true,
  )


  final int? defaultAmount;



  @JsonKey(
    
    name: r'hasInstructions',
    required: true,
    includeIfNull: false,
  )


  final bool hasInstructions;



  @JsonKey(
    
    name: r'paymentInstructions',
    required: true,
    includeIfNull: true,
  )


  final String? paymentInstructions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActiveAgentPoliciesDtoOutputDeposit &&
      other.required_ == required_ &&
      other.defaultAmount == defaultAmount &&
      other.hasInstructions == hasInstructions &&
      other.paymentInstructions == paymentInstructions;

    @override
    int get hashCode =>
        required_.hashCode +
        (defaultAmount == null ? 0 : defaultAmount.hashCode) +
        hasInstructions.hashCode +
        (paymentInstructions == null ? 0 : paymentInstructions.hashCode);

  factory ActiveAgentPoliciesDtoOutputDeposit.fromJson(Map<String, dynamic> json) => _$ActiveAgentPoliciesDtoOutputDepositFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveAgentPoliciesDtoOutputDepositToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

