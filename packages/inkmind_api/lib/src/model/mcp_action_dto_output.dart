//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/mcp_action_dto_output_diff.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mcp_action_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class McpActionDtoOutput {
  /// Returns a new [McpActionDtoOutput] instance.
  McpActionDtoOutput({

    required  this.id,

    required  this.conversationId,

    required  this.messageId,

    required  this.toolName,

    required  this.args,

    required  this.status,

    required  this.diff,

    required  this.executedAt,

    required  this.undoExpiresAt,

    required  this.createdAt,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: false,
  )


  final String conversationId;



  @JsonKey(
    
    name: r'messageId',
    required: true,
    includeIfNull: false,
  )


  final String messageId;



  @JsonKey(
    
    name: r'toolName',
    required: true,
    includeIfNull: false,
  )


  final String toolName;



  @JsonKey(
    
    name: r'args',
    required: true,
    includeIfNull: false,
  )


  final Map<String, Object> args;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: McpActionDtoOutputStatusEnum.unknownDefaultOpenApi,
  )


  final McpActionDtoOutputStatusEnum status;



  @JsonKey(
    
    name: r'diff',
    required: true,
    includeIfNull: false,
  )


  final McpActionDtoOutputDiff diff;



  @JsonKey(
    
    name: r'executedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? executedAt;



  @JsonKey(
    
    name: r'undoExpiresAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? undoExpiresAt;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is McpActionDtoOutput &&
      other.id == id &&
      other.conversationId == conversationId &&
      other.messageId == messageId &&
      other.toolName == toolName &&
      other.args == args &&
      other.status == status &&
      other.diff == diff &&
      other.executedAt == executedAt &&
      other.undoExpiresAt == undoExpiresAt &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        conversationId.hashCode +
        messageId.hashCode +
        toolName.hashCode +
        args.hashCode +
        status.hashCode +
        diff.hashCode +
        (executedAt == null ? 0 : executedAt.hashCode) +
        (undoExpiresAt == null ? 0 : undoExpiresAt.hashCode) +
        createdAt.hashCode;

  factory McpActionDtoOutput.fromJson(Map<String, dynamic> json) => _$McpActionDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$McpActionDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum McpActionDtoOutputStatusEnum {
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'editing')
editing(r'editing'),
@JsonValue(r'executing')
executing(r'executing'),
@JsonValue(r'done')
done(r'done'),
@JsonValue(r'cancelled')
cancelled(r'cancelled'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const McpActionDtoOutputStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


