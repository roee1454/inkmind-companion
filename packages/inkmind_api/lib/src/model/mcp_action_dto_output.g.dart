// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_action_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpActionDtoOutput _$McpActionDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('McpActionDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'conversationId',
      'messageId',
      'toolName',
      'args',
      'status',
      'diff',
      'executedAt',
      'undoExpiresAt',
      'createdAt',
    ],
  );
  final val = McpActionDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    conversationId: $checkedConvert('conversationId', (v) => v as String),
    messageId: $checkedConvert('messageId', (v) => v as String),
    toolName: $checkedConvert('toolName', (v) => v as String),
    args: $checkedConvert(
      'args',
      (v) =>
          (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$McpActionDtoOutputStatusEnumEnumMap,
        v,
        unknownValue: McpActionDtoOutputStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    diff: $checkedConvert(
      'diff',
      (v) => McpActionDtoOutputDiff.fromJson(v as Map<String, dynamic>),
    ),
    executedAt: $checkedConvert(
      'executedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    undoExpiresAt: $checkedConvert(
      'undoExpiresAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$McpActionDtoOutputToJson(McpActionDtoOutput instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversationId': instance.conversationId,
      'messageId': instance.messageId,
      'toolName': instance.toolName,
      'args': instance.args,
      'status': _$McpActionDtoOutputStatusEnumEnumMap[instance.status]!,
      'diff': instance.diff.toJson(),
      'executedAt': instance.executedAt?.toIso8601String(),
      'undoExpiresAt': instance.undoExpiresAt?.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$McpActionDtoOutputStatusEnumEnumMap = {
  McpActionDtoOutputStatusEnum.pending: 'pending',
  McpActionDtoOutputStatusEnum.editing: 'editing',
  McpActionDtoOutputStatusEnum.executing: 'executing',
  McpActionDtoOutputStatusEnum.done: 'done',
  McpActionDtoOutputStatusEnum.cancelled: 'cancelled',
  McpActionDtoOutputStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
