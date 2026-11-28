//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/mcp_action_dto_output_diff_rows_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mcp_action_dto_output_diff.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class McpActionDtoOutputDiff {
  /// Returns a new [McpActionDtoOutputDiff] instance.
  McpActionDtoOutputDiff({

    required  this.summary,

    required  this.rows,
  });

  @JsonKey(
    
    name: r'summary',
    required: true,
    includeIfNull: false,
  )


  final String summary;



  @JsonKey(
    
    name: r'rows',
    required: true,
    includeIfNull: false,
  )


  final List<McpActionDtoOutputDiffRowsInner> rows;





    @override
    bool operator ==(Object other) => identical(this, other) || other is McpActionDtoOutputDiff &&
      other.summary == summary &&
      other.rows == rows;

    @override
    int get hashCode =>
        summary.hashCode +
        rows.hashCode;

  factory McpActionDtoOutputDiff.fromJson(Map<String, dynamic> json) => _$McpActionDtoOutputDiffFromJson(json);

  Map<String, dynamic> toJson() => _$McpActionDtoOutputDiffToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

