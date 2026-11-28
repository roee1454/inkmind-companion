//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_actions_inner.dart';
import 'package:inkmind_api/src/model/mcp_conversation_detail_dto_output_messages_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'send_mcp_message_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendMcpMessageResultDtoOutput {
  /// Returns a new [SendMcpMessageResultDtoOutput] instance.
  SendMcpMessageResultDtoOutput({

    required  this.assistantMessage,

    required  this.actions,
  });

  @JsonKey(
    
    name: r'assistantMessage',
    required: true,
    includeIfNull: false,
  )


  final McpConversationDetailDtoOutputMessagesInner assistantMessage;



  @JsonKey(
    
    name: r'actions',
    required: true,
    includeIfNull: false,
  )


  final List<McpConversationDetailDtoOutputActionsInner> actions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendMcpMessageResultDtoOutput &&
      other.assistantMessage == assistantMessage &&
      other.actions == actions;

    @override
    int get hashCode =>
        assistantMessage.hashCode +
        actions.hashCode;

  factory SendMcpMessageResultDtoOutput.fromJson(Map<String, dynamic> json) => _$SendMcpMessageResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$SendMcpMessageResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

