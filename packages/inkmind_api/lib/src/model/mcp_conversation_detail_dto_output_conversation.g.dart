// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_conversation_detail_dto_output_conversation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpConversationDetailDtoOutputConversation
_$McpConversationDetailDtoOutputConversationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('McpConversationDetailDtoOutputConversation', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'title',
      'channel',
      'lastMessageAt',
      'lastReadAt',
      'createdAt',
    ],
  );
  final val = McpConversationDetailDtoOutputConversation(
    id: $checkedConvert('id', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    channel: $checkedConvert(
      'channel',
      (v) => $enumDecode(
        _$McpConversationDetailDtoOutputConversationChannelEnumEnumMap,
        v,
        unknownValue: McpConversationDetailDtoOutputConversationChannelEnum
            .unknownDefaultOpenApi,
      ),
    ),
    lastMessageAt: $checkedConvert(
      'lastMessageAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lastReadAt: $checkedConvert(
      'lastReadAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$McpConversationDetailDtoOutputConversationToJson(
  McpConversationDetailDtoOutputConversation instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'channel':
      _$McpConversationDetailDtoOutputConversationChannelEnumEnumMap[instance
          .channel]!,
  'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
  'lastReadAt': instance.lastReadAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$McpConversationDetailDtoOutputConversationChannelEnumEnumMap = {
  McpConversationDetailDtoOutputConversationChannelEnum.web: 'web',
  McpConversationDetailDtoOutputConversationChannelEnum.whatsapp: 'whatsapp',
  McpConversationDetailDtoOutputConversationChannelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
