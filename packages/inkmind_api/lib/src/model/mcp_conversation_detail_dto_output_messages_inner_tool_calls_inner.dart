//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'mcp_conversation_detail_dto_output_messages_inner_tool_calls_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class McpConversationDetailDtoOutputMessagesInnerToolCallsInner {
  /// Returns a new [McpConversationDetailDtoOutputMessagesInnerToolCallsInner] instance.
  McpConversationDetailDtoOutputMessagesInnerToolCallsInner({

    required  this.toolName,

    required  this.args,

    required  this.status,

    required  this.summary,

     this.rowCount,

     this.data,
  });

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
  unknownEnumValue: McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum.unknownDefaultOpenApi,
  )


  final McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum status;



  @JsonKey(
    
    name: r'summary',
    required: true,
    includeIfNull: false,
  )


  final String summary;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'rowCount',
    required: false,
    includeIfNull: false,
  )


  final int? rowCount;



  @JsonKey(
    
    name: r'data',
    required: false,
    includeIfNull: false,
  )


  final Object? data;





    @override
    bool operator ==(Object other) => identical(this, other) || other is McpConversationDetailDtoOutputMessagesInnerToolCallsInner &&
      other.toolName == toolName &&
      other.args == args &&
      other.status == status &&
      other.summary == summary &&
      other.rowCount == rowCount &&
      other.data == data;

    @override
    int get hashCode =>
        toolName.hashCode +
        args.hashCode +
        status.hashCode +
        summary.hashCode +
        rowCount.hashCode +
        (data == null ? 0 : data.hashCode);

  factory McpConversationDetailDtoOutputMessagesInnerToolCallsInner.fromJson(Map<String, dynamic> json) => _$McpConversationDetailDtoOutputMessagesInnerToolCallsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$McpConversationDetailDtoOutputMessagesInnerToolCallsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum {
@JsonValue(r'success')
success(r'success'),
@JsonValue(r'error')
error(r'error'),
@JsonValue(r'pending_approval')
pendingApproval(r'pending_approval'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


