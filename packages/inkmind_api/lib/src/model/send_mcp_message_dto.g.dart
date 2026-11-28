// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_mcp_message_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMcpMessageDto _$SendMcpMessageDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SendMcpMessageDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['text']);
      final val = SendMcpMessageDto(
        text: $checkedConvert('text', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SendMcpMessageDtoToJson(SendMcpMessageDto instance) =>
    <String, dynamic>{'text': instance.text};
