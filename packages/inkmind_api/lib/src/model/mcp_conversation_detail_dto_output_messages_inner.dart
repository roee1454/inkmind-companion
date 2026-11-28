//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_messages_inner_tool_calls_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mcp_conversation_detail_dto_output_messages_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class McpConversationDetailDtoOutputMessagesInner {
  /// Returns a new [McpConversationDetailDtoOutputMessagesInner] instance.
  McpConversationDetailDtoOutputMessagesInner({

    required  this.id,

    required  this.conversationId,

    required  this.role,

    required  this.body,

    required  this.toolCalls,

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
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: McpConversationDetailDtoOutputMessagesInnerRoleEnum.unknownDefaultOpenApi,
  )


  final McpConversationDetailDtoOutputMessagesInnerRoleEnum role;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



  @JsonKey(
    
    name: r'toolCalls',
    required: true,
    includeIfNull: false,
  )


  final List<McpConversationDetailDtoOutputMessagesInnerToolCallsInner> toolCalls;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is McpConversationDetailDtoOutputMessagesInner &&
      other.id == id &&
      other.conversationId == conversationId &&
      other.role == role &&
      other.body == body &&
      other.toolCalls == toolCalls &&
      other.createdAt == createdAt;

    @override
    int get hashCode =>
        id.hashCode +
        conversationId.hashCode +
        role.hashCode +
        body.hashCode +
        toolCalls.hashCode +
        createdAt.hashCode;

  factory McpConversationDetailDtoOutputMessagesInner.fromJson(Map<String, dynamic> json) => _$McpConversationDetailDtoOutputMessagesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$McpConversationDetailDtoOutputMessagesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum McpConversationDetailDtoOutputMessagesInnerRoleEnum {
@JsonValue(r'owner')
owner(r'owner'),
@JsonValue(r'assistant')
assistant(r'assistant'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const McpConversationDetailDtoOutputMessagesInnerRoleEnum(this.value);

final String value;

@override
String toString() => value;
}


