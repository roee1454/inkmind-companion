//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'active_agent_policies_dto_output_health_declaration.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveAgentPoliciesDtoOutputHealthDeclaration {
  /// Returns a new [ActiveAgentPoliciesDtoOutputHealthDeclaration] instance.
  ActiveAgentPoliciesDtoOutputHealthDeclaration({

    required  this.formUrl,

    required  this.validityMonths,

    required  this.validityText,

    required  this.isConfigured,
  });

  @JsonKey(
    
    name: r'formUrl',
    required: true,
    includeIfNull: true,
  )


  final String? formUrl;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'validityMonths',
    required: true,
    includeIfNull: false,
  )


  final int validityMonths;



  @JsonKey(
    
    name: r'validityText',
    required: true,
    includeIfNull: false,
  )


  final String validityText;



  @JsonKey(
    
    name: r'isConfigured',
    required: true,
    includeIfNull: false,
  )


  final bool isConfigured;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActiveAgentPoliciesDtoOutputHealthDeclaration &&
      other.formUrl == formUrl &&
      other.validityMonths == validityMonths &&
      other.validityText == validityText &&
      other.isConfigured == isConfigured;

    @override
    int get hashCode =>
        (formUrl == null ? 0 : formUrl.hashCode) +
        validityMonths.hashCode +
        validityText.hashCode +
        isConfigured.hashCode;

  factory ActiveAgentPoliciesDtoOutputHealthDeclaration.fromJson(Map<String, dynamic> json) => _$ActiveAgentPoliciesDtoOutputHealthDeclarationFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveAgentPoliciesDtoOutputHealthDeclarationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

