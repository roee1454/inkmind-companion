// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_mcp_message_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMcpMessageResultDtoOutput _$SendMcpMessageResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SendMcpMessageResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['assistantMessage', 'actions']);
  final val = SendMcpMessageResultDtoOutput(
    assistantMessage: $checkedConvert(
      'assistantMessage',
      (v) => McpConversationDetailDtoOutputMessagesInner.fromJson(
        v as Map<String, dynamic>,
      ),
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

Map<String, dynamic> _$SendMcpMessageResultDtoOutputToJson(
  SendMcpMessageResultDtoOutput instance,
) => <String, dynamic>{
  'assistantMessage': instance.assistantMessage.toJson(),
  'actions': instance.actions.map((e) => e.toJson()).toList(),
};
