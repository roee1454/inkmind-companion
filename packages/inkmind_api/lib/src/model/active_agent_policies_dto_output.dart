//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/active_agent_policies_dto_output_deposit.dart';
import 'package:inkmind_api/src/model/active_agent_policies_dto_output_health_declaration.dart';
import 'package:inkmind_api/src/model/active_agent_policies_dto_output_cancellation.dart';
import 'package:inkmind_api/src/model/active_agent_policies_dto_output_iron_rules.dart';
import 'package:json_annotation/json_annotation.dart';

part 'active_agent_policies_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveAgentPoliciesDtoOutput {
  /// Returns a new [ActiveAgentPoliciesDtoOutput] instance.
  ActiveAgentPoliciesDtoOutput({

    required  this.studioName,

    required  this.healthDeclaration,

    required  this.cancellation,

    required  this.deposit,

    required  this.reviewLink,

    required  this.ironRules,
  });

  @JsonKey(
    
    name: r'studioName',
    required: true,
    includeIfNull: false,
  )


  final String studioName;



  @JsonKey(
    
    name: r'healthDeclaration',
    required: true,
    includeIfNull: false,
  )


  final ActiveAgentPoliciesDtoOutputHealthDeclaration healthDeclaration;



  @JsonKey(
    
    name: r'cancellation',
    required: true,
    includeIfNull: false,
  )


  final ActiveAgentPoliciesDtoOutputCancellation cancellation;



  @JsonKey(
    
    name: r'deposit',
    required: true,
    includeIfNull: false,
  )


  final ActiveAgentPoliciesDtoOutputDeposit deposit;



  @JsonKey(
    
    name: r'reviewLink',
    required: true,
    includeIfNull: true,
  )


  final String? reviewLink;



  @JsonKey(
    
    name: r'ironRules',
    required: true,
    includeIfNull: false,
  )


  final ActiveAgentPoliciesDtoOutputIronRules ironRules;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActiveAgentPoliciesDtoOutput &&
      other.studioName == studioName &&
      other.healthDeclaration == healthDeclaration &&
      other.cancellation == cancellation &&
      other.deposit == deposit &&
      other.reviewLink == reviewLink &&
      other.ironRules == ironRules;

    @override
    int get hashCode =>
        studioName.hashCode +
        healthDeclaration.hashCode +
        cancellation.hashCode +
        deposit.hashCode +
        (reviewLink == null ? 0 : reviewLink.hashCode) +
        ironRules.hashCode;

  factory ActiveAgentPoliciesDtoOutput.fromJson(Map<String, dynamic> json) => _$ActiveAgentPoliciesDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveAgentPoliciesDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

