// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageDtoOutput _$MessageDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MessageDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'direction',
      'senderType',
      'senderStaffId',
      'senderStaffName',
      'type',
      'body',
      'mediaUrl',
      'mediaDownloadUrl',
      'mediaMime',
      'mediaName',
      'mediaBytes',
      'mediaWidth',
      'mediaHeight',
      'audio',
      'status',
      'timestamp',
      'replyToWamid',
      'quoted',
      'customerReaction',
      'studioReaction',
      'errorDetail',
      'seen',
      'mediaCategory',
      'whatsappMessageId',
      'appointmentId',
      'clientId',
      'answersParkedQuestion',
    ],
  );
  final val = MessageDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    direction: $checkedConvert(
      'direction',
      (v) => $enumDecode(
        _$MessageDtoOutputDirectionEnumEnumMap,
        v,
        unknownValue: MessageDtoOutputDirectionEnum.unknownDefaultOpenApi,
      ),
    ),
    senderType: $checkedConvert(
      'senderType',
      (v) => $enumDecode(
        _$MessageDtoOutputSenderTypeEnumEnumMap,
        v,
        unknownValue: MessageDtoOutputSenderTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    senderStaffId: $checkedConvert('senderStaffId', (v) => v as String?),
    senderStaffName: $checkedConvert('senderStaffName', (v) => v as String?),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$MessageDtoOutputTypeEnumEnumMap,
        v,
        unknownValue: MessageDtoOutputTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    body: $checkedConvert('body', (v) => v as String),
    mediaUrl: $checkedConvert('mediaUrl', (v) => v as String?),
    mediaDownloadUrl: $checkedConvert('mediaDownloadUrl', (v) => v as String?),
    mediaMime: $checkedConvert('mediaMime', (v) => v as String?),
    mediaName: $checkedConvert('mediaName', (v) => v as String?),
    mediaBytes: $checkedConvert('mediaBytes', (v) => (v as num?)?.toInt()),
    mediaWidth: $checkedConvert('mediaWidth', (v) => (v as num?)?.toInt()),
    mediaHeight: $checkedConvert('mediaHeight', (v) => (v as num?)?.toInt()),
    audio: $checkedConvert(
      'audio',
      (v) => v == null
          ? null
          : MessageDtoOutputAudio.fromJson(v as Map<String, dynamic>),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecodeNullable(
        _$MessageDtoOutputStatusEnumEnumMap,
        v,
        unknownValue: MessageDtoOutputStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    timestamp: $checkedConvert('timestamp', (v) => DateTime.parse(v as String)),
    replyToWamid: $checkedConvert('replyToWamid', (v) => v as String?),
    quoted: $checkedConvert(
      'quoted',
      (v) => v == null
          ? null
          : MessageDtoOutputQuoted.fromJson(v as Map<String, dynamic>),
    ),
    customerReaction: $checkedConvert('customerReaction', (v) => v as String?),
    studioReaction: $checkedConvert('studioReaction', (v) => v as String?),
    errorDetail: $checkedConvert('errorDetail', (v) => v as String?),
    seen: $checkedConvert('seen', (v) => v as bool),
    mediaCategory: $checkedConvert(
      'mediaCategory',
      (v) => $enumDecodeNullable(
        _$MessageDtoOutputMediaCategoryEnumEnumMap,
        v,
        unknownValue: MessageDtoOutputMediaCategoryEnum.unknownDefaultOpenApi,
      ),
    ),
    whatsappMessageId: $checkedConvert('whatsappMessageId', (v) => v as String),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
    clientId: $checkedConvert('clientId', (v) => v as String?),
    answersParkedQuestion: $checkedConvert(
      'answersParkedQuestion',
      (v) => v as String?,
    ),
  );
  return val;
});

Map<String, dynamic> _$MessageDtoOutputToJson(
  MessageDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'direction': _$MessageDtoOutputDirectionEnumEnumMap[instance.direction]!,
  'senderType': _$MessageDtoOutputSenderTypeEnumEnumMap[instance.senderType]!,
  'senderStaffId': instance.senderStaffId,
  'senderStaffName': instance.senderStaffName,
  'type': _$MessageDtoOutputTypeEnumEnumMap[instance.type]!,
  'body': instance.body,
  'mediaUrl': instance.mediaUrl,
  'mediaDownloadUrl': instance.mediaDownloadUrl,
  'mediaMime': instance.mediaMime,
  'mediaName': instance.mediaName,
  'mediaBytes': instance.mediaBytes,
  'mediaWidth': instance.mediaWidth,
  'mediaHeight': instance.mediaHeight,
  'audio': instance.audio?.toJson(),
  'status': _$MessageDtoOutputStatusEnumEnumMap[instance.status],
  'timestamp': instance.timestamp.toIso8601String(),
  'replyToWamid': instance.replyToWamid,
  'quoted': instance.quoted?.toJson(),
  'customerReaction': instance.customerReaction,
  'studioReaction': instance.studioReaction,
  'errorDetail': instance.errorDetail,
  'seen': instance.seen,
  'mediaCategory':
      _$MessageDtoOutputMediaCategoryEnumEnumMap[instance.mediaCategory],
  'whatsappMessageId': instance.whatsappMessageId,
  'appointmentId': instance.appointmentId,
  'clientId': instance.clientId,
  'answersParkedQuestion': instance.answersParkedQuestion,
};

const _$MessageDtoOutputDirectionEnumEnumMap = {
  MessageDtoOutputDirectionEnum.inbound: 'inbound',
  MessageDtoOutputDirectionEnum.outbound: 'outbound',
  MessageDtoOutputDirectionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MessageDtoOutputSenderTypeEnumEnumMap = {
  MessageDtoOutputSenderTypeEnum.customer: 'customer',
  MessageDtoOutputSenderTypeEnum.aiBot: 'ai_bot',
  MessageDtoOutputSenderTypeEnum.staff: 'staff',
  MessageDtoOutputSenderTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MessageDtoOutputTypeEnumEnumMap = {
  MessageDtoOutputTypeEnum.text: 'text',
  MessageDtoOutputTypeEnum.image: 'image',
  MessageDtoOutputTypeEnum.audio: 'audio',
  MessageDtoOutputTypeEnum.document: 'document',
  MessageDtoOutputTypeEnum.template: 'template',
  MessageDtoOutputTypeEnum.interactive: 'interactive',
  MessageDtoOutputTypeEnum.video: 'video',
  MessageDtoOutputTypeEnum.location: 'location',
  MessageDtoOutputTypeEnum.sticker: 'sticker',
  MessageDtoOutputTypeEnum.contacts: 'contacts',
  MessageDtoOutputTypeEnum.reaction: 'reaction',
  MessageDtoOutputTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$MessageDtoOutputStatusEnumEnumMap = {
  MessageDtoOutputStatusEnum.sent: 'sent',
  MessageDtoOutputStatusEnum.delivered: 'delivered',
  MessageDtoOutputStatusEnum.read: 'read',
  MessageDtoOutputStatusEnum.failed: 'failed',
  MessageDtoOutputStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$MessageDtoOutputMediaCategoryEnumEnumMap = {
  MessageDtoOutputMediaCategoryEnum.inspiration: 'inspiration',
  MessageDtoOutputMediaCategoryEnum.verification: 'verification',
  MessageDtoOutputMediaCategoryEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
