//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'active_agent_policies_dto_output_iron_rules.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveAgentPoliciesDtoOutputIronRules {
  /// Returns a new [ActiveAgentPoliciesDtoOutputIronRules] instance.
  ActiveAgentPoliciesDtoOutputIronRules({

    required  this.count,

    required  this.customInstructions,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;



  @JsonKey(
    
    name: r'customInstructions',
    required: true,
    includeIfNull: true,
  )


  final String? customInstructions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActiveAgentPoliciesDtoOutputIronRules &&
      other.count == count &&
      other.customInstructions == customInstructions;

    @override
    int get hashCode =>
        count.hashCode +
        (customInstructions == null ? 0 : customInstructions.hashCode);

  factory ActiveAgentPoliciesDtoOutputIronRules.fromJson(Map<String, dynamic> json) => _$ActiveAgentPoliciesDtoOutputIronRulesFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveAgentPoliciesDtoOutputIronRulesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

