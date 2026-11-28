// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'whats_app_error_log_dto_output_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WhatsAppErrorLogDtoOutputInner _$WhatsAppErrorLogDtoOutputInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WhatsAppErrorLogDtoOutputInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'source', 'message', 'createdAt'],
  );
  final val = WhatsAppErrorLogDtoOutputInner(
    id: $checkedConvert('id', (v) => v as String),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(
        _$WhatsAppErrorLogDtoOutputInnerSource_EnumEnumMap,
        v,
        unknownValue:
            WhatsAppErrorLogDtoOutputInnerSource_Enum.unknownDefaultOpenApi,
      ),
    ),
    message: $checkedConvert('message', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$WhatsAppErrorLogDtoOutputInnerToJson(
  WhatsAppErrorLogDtoOutputInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'source':
      _$WhatsAppErrorLogDtoOutputInnerSource_EnumEnumMap[instance.source_]!,
  'message': instance.message,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$WhatsAppErrorLogDtoOutputInnerSource_EnumEnumMap = {
  WhatsAppErrorLogDtoOutputInnerSource_Enum.webhookSignature:
      'webhook_signature',
  WhatsAppErrorLogDtoOutputInnerSource_Enum.webhookProcessing:
      'webhook_processing',
  WhatsAppErrorLogDtoOutputInnerSource_Enum.testConnection: 'test_connection',
  WhatsAppErrorLogDtoOutputInnerSource_Enum.conversationTurnQueue:
      'conversation_turn_queue',
  WhatsAppErrorLogDtoOutputInnerSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
