// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_conversation_detail_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpConversationDetailDtoOutput _$McpConversationDetailDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('McpConversationDetailDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['conversation', 'messages', 'actions']);
  final val = McpConversationDetailDtoOutput(
    conversation: $checkedConvert(
      'conversation',
      (v) => McpConversationDetailDtoOutputConversation.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
    messages: $checkedConvert(
      'messages',
      (v) => (v as List<dynamic>)
          .map(
            (e) => McpConversationDetailDtoOutputMessagesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    actions: $checkedConvert(
      'actions',
      (v) => (v as List<dynamic>)
          .map(
            (e) => McpConversationDetailDtoOutputActionsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$McpConversationDetailDtoOutputToJson(
  McpConversationDetailDtoOutput instance,
) => <String, dynamic>{
  'conversation': instance.conversation.toJson(),
  'messages': instance.messages.map((e) => e.toJson()).toList(),
  'actions': instance.actions.map((e) => e.toJson()).toList(),
};
