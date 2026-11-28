//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_actions_inner.dart';
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_conversation.dart';
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_messages_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mcp_conversation_detail_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class McpConversationDetailDtoOutput {
  /// Returns a new [McpConversationDetailDtoOutput] instance.
  McpConversationDetailDtoOutput({

    required  this.conversation,

    required  this.messages,

    required  this.actions,
  });

  @JsonKey(
    
    name: r'conversation',
    required: true,
    includeIfNull: false,
  )


  final McpConversationDetailDtoOutputConversation conversation;



  @JsonKey(
    
    name: r'messages',
    required: true,
    includeIfNull: false,
  )


  final List<McpConversationDetailDtoOutputMessagesInner> messages;



  @JsonKey(
    
    name: r'actions',
    required: true,
    includeIfNull: false,
  )


  final List<McpConversationDetailDtoOutputActionsInner> actions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is McpConversationDetailDtoOutput &&
      other.conversation == conversation &&
      other.messages == messages &&
      other.actions == actions;

    @override
    int get hashCode =>
        conversation.hashCode +
        messages.hashCode +
        actions.hashCode;

  factory McpConversationDetailDtoOutput.fromJson(Map<String, dynamic> json) => _$McpConversationDetailDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$McpConversationDetailDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

