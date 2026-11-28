// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_conversation_detail_dto_output_messages_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpConversationDetailDtoOutputMessagesInner
_$McpConversationDetailDtoOutputMessagesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('McpConversationDetailDtoOutputMessagesInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'conversationId',
      'role',
      'body',
      'toolCalls',
      'createdAt',
    ],
  );
  final val = McpConversationDetailDtoOutputMessagesInner(
    id: $checkedConvert('id', (v) => v as String),
    conversationId: $checkedConvert('conversationId', (v) => v as String),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(
        _$McpConversationDetailDtoOutputMessagesInnerRoleEnumEnumMap,
        v,
        unknownValue: McpConversationDetailDtoOutputMessagesInnerRoleEnum
            .unknownDefaultOpenApi,
      ),
    ),
    body: $checkedConvert('body', (v) => v as String),
    toolCalls: $checkedConvert(
      'toolCalls',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                McpConversationDetailDtoOutputMessagesInnerToolCallsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
          )
          .toList(),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$McpConversationDetailDtoOutputMessagesInnerToJson(
  McpConversationDetailDtoOutputMessagesInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'conversationId': instance.conversationId,
  'role':
      _$McpConversationDetailDtoOutputMessagesInnerRoleEnumEnumMap[instance
          .role]!,
  'body': instance.body,
  'toolCalls': instance.toolCalls.map((e) => e.toJson()).toList(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$McpConversationDetailDtoOutputMessagesInnerRoleEnumEnumMap = {
  McpConversationDetailDtoOutputMessagesInnerRoleEnum.owner: 'owner',
  McpConversationDetailDtoOutputMessagesInnerRoleEnum.assistant: 'assistant',
  McpConversationDetailDtoOutputMessagesInnerRoleEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
