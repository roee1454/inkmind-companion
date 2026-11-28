//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'active_agent_policies_dto_output_cancellation.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ActiveAgentPoliciesDtoOutputCancellation {
  /// Returns a new [ActiveAgentPoliciesDtoOutputCancellation] instance.
  ActiveAgentPoliciesDtoOutputCancellation({

    required  this.cutoffHours,

    required  this.summaryText,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'cutoffHours',
    required: true,
    includeIfNull: false,
  )


  final int cutoffHours;



  @JsonKey(
    
    name: r'summaryText',
    required: true,
    includeIfNull: false,
  )


  final String summaryText;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ActiveAgentPoliciesDtoOutputCancellation &&
      other.cutoffHours == cutoffHours &&
      other.summaryText == summaryText;

    @override
    int get hashCode =>
        cutoffHours.hashCode +
        summaryText.hashCode;

  factory ActiveAgentPoliciesDtoOutputCancellation.fromJson(Map<String, dynamic> json) => _$ActiveAgentPoliciesDtoOutputCancellationFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveAgentPoliciesDtoOutputCancellationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

