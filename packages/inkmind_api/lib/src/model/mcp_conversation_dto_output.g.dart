// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_conversation_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpConversationDtoOutput _$McpConversationDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('McpConversationDtoOutput', json, ($checkedConvert) {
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
  final val = McpConversationDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    channel: $checkedConvert(
      'channel',
      (v) => $enumDecode(
        _$McpConversationDtoOutputChannelEnumEnumMap,
        v,
        unknownValue: McpConversationDtoOutputChannelEnum.unknownDefaultOpenApi,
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

Map<String, dynamic> _$McpConversationDtoOutputToJson(
  McpConversationDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'channel': _$McpConversationDtoOutputChannelEnumEnumMap[instance.channel]!,
  'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
  'lastReadAt': instance.lastReadAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$McpConversationDtoOutputChannelEnumEnumMap = {
  McpConversationDtoOutputChannelEnum.web: 'web',
  McpConversationDtoOutputChannelEnum.whatsapp: 'whatsapp',
  McpConversationDtoOutputChannelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
