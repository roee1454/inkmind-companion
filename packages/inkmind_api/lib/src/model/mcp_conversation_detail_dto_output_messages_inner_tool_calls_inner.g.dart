// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_conversation_detail_dto_output_messages_inner_tool_calls_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpConversationDetailDtoOutputMessagesInnerToolCallsInner
_$McpConversationDetailDtoOutputMessagesInnerToolCallsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'McpConversationDetailDtoOutputMessagesInnerToolCallsInner',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const ['toolName', 'args', 'status', 'summary'],
    );
    final val = McpConversationDetailDtoOutputMessagesInnerToolCallsInner(
      toolName: $checkedConvert('toolName', (v) => v as String),
      args: $checkedConvert(
        'args',
        (v) =>
            (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
      ),
      status: $checkedConvert(
        'status',
        (v) => $enumDecode(
          _$McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnumEnumMap,
          v,
          unknownValue:
              McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum
                  .unknownDefaultOpenApi,
        ),
      ),
      summary: $checkedConvert('summary', (v) => v as String),
      rowCount: $checkedConvert('rowCount', (v) => (v as num?)?.toInt()),
      data: $checkedConvert('data', (v) => v),
    );
    return val;
  },
);

Map<String, dynamic>
_$McpConversationDetailDtoOutputMessagesInnerToolCallsInnerToJson(
  McpConversationDetailDtoOutputMessagesInnerToolCallsInner instance,
) => <String, dynamic>{
  'toolName': instance.toolName,
  'args': instance.args,
  'status':
      _$McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnumEnumMap[instance
          .status]!,
  'summary': instance.summary,
  'rowCount': ?instance.rowCount,
  'data': ?instance.data,
};

const _$McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnumEnumMap =
    {
      McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum
              .success:
          'success',
      McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum.error:
          'error',
      McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum
              .pendingApproval:
          'pending_approval',
      McpConversationDetailDtoOutputMessagesInnerToolCallsInnerStatusEnum
              .unknownDefaultOpenApi:
          'unknown_default_open_api',
    };
