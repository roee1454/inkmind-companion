//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'mcp_action_dto_output_diff_rows_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class McpActionDtoOutputDiffRowsInner {
  /// Returns a new [McpActionDtoOutputDiffRowsInner] instance.
  McpActionDtoOutputDiffRowsInner({

    required  this.label,

    required  this.before,

    required  this.after,
  });

  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'before',
    required: true,
    includeIfNull: false,
  )


  final String before;



  @JsonKey(
    
    name: r'after',
    required: true,
    includeIfNull: false,
  )


  final String after;





    @override
    bool operator ==(Object other) => identical(this, other) || other is McpActionDtoOutputDiffRowsInner &&
      other.label == label &&
      other.before == before &&
      other.after == after;

    @override
    int get hashCode =>
        label.hashCode +
        before.hashCode +
        after.hashCode;

  factory McpActionDtoOutputDiffRowsInner.fromJson(Map<String, dynamic> json) => _$McpActionDtoOutputDiffRowsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$McpActionDtoOutputDiffRowsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

