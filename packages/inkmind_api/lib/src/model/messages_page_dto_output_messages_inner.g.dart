// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'messages_page_dto_output_messages_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessagesPageDtoOutputMessagesInner _$MessagesPageDtoOutputMessagesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MessagesPageDtoOutputMessagesInner', json, (
  $checkedConvert,
) {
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
  final val = MessagesPageDtoOutputMessagesInner(
    id: $checkedConvert('id', (v) => v as String),
    direction: $checkedConvert(
      'direction',
      (v) => $enumDecode(
        _$MessagesPageDtoOutputMessagesInnerDirectionEnumEnumMap,
        v,
        unknownValue: MessagesPageDtoOutputMessagesInnerDirectionEnum
            .unknownDefaultOpenApi,
      ),
    ),
    senderType: $checkedConvert(
      'senderType',
      (v) => $enumDecode(
        _$MessagesPageDtoOutputMessagesInnerSenderTypeEnumEnumMap,
        v,
        unknownValue: MessagesPageDtoOutputMessagesInnerSenderTypeEnum
            .unknownDefaultOpenApi,
      ),
    ),
    senderStaffId: $checkedConvert('senderStaffId', (v) => v as String?),
    senderStaffName: $checkedConvert('senderStaffName', (v) => v as String?),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$MessagesPageDtoOutputMessagesInnerTypeEnumEnumMap,
        v,
        unknownValue:
            MessagesPageDtoOutputMessagesInnerTypeEnum.unknownDefaultOpenApi,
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
        _$MessagesPageDtoOutputMessagesInnerStatusEnumEnumMap,
        v,
        unknownValue:
            MessagesPageDtoOutputMessagesInnerStatusEnum.unknownDefaultOpenApi,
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
        _$MessagesPageDtoOutputMessagesInnerMediaCategoryEnumEnumMap,
        v,
        unknownValue: MessagesPageDtoOutputMessagesInnerMediaCategoryEnum
            .unknownDefaultOpenApi,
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

Map<String, dynamic> _$MessagesPageDtoOutputMessagesInnerToJson(
  MessagesPageDtoOutputMessagesInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'direction':
      _$MessagesPageDtoOutputMessagesInnerDirectionEnumEnumMap[instance
          .direction]!,
  'senderType':
      _$MessagesPageDtoOutputMessagesInnerSenderTypeEnumEnumMap[instance
          .senderType]!,
  'senderStaffId': instance.senderStaffId,
  'senderStaffName': instance.senderStaffName,
  'type': _$MessagesPageDtoOutputMessagesInnerTypeEnumEnumMap[instance.type]!,
  'body': instance.body,
  'mediaUrl': instance.mediaUrl,
  'mediaDownloadUrl': instance.mediaDownloadUrl,
  'mediaMime': instance.mediaMime,
  'mediaName': instance.mediaName,
  'mediaBytes': instance.mediaBytes,
  'mediaWidth': instance.mediaWidth,
  'mediaHeight': instance.mediaHeight,
  'audio': instance.audio?.toJson(),
  'status':
      _$MessagesPageDtoOutputMessagesInnerStatusEnumEnumMap[instance.status],
  'timestamp': instance.timestamp.toIso8601String(),
  'replyToWamid': instance.replyToWamid,
  'quoted': instance.quoted?.toJson(),
  'customerReaction': instance.customerReaction,
  'studioReaction': instance.studioReaction,
  'errorDetail': instance.errorDetail,
  'seen': instance.seen,
  'mediaCategory':
      _$MessagesPageDtoOutputMessagesInnerMediaCategoryEnumEnumMap[instance
          .mediaCategory],
  'whatsappMessageId': instance.whatsappMessageId,
  'appointmentId': instance.appointmentId,
  'clientId': instance.clientId,
  'answersParkedQuestion': instance.answersParkedQuestion,
};

const _$MessagesPageDtoOutputMessagesInnerDirectionEnumEnumMap = {
  MessagesPageDtoOutputMessagesInnerDirectionEnum.inbound: 'inbound',
  MessagesPageDtoOutputMessagesInnerDirectionEnum.outbound: 'outbound',
  MessagesPageDtoOutputMessagesInnerDirectionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MessagesPageDtoOutputMessagesInnerSenderTypeEnumEnumMap = {
  MessagesPageDtoOutputMessagesInnerSenderTypeEnum.customer: 'customer',
  MessagesPageDtoOutputMessagesInnerSenderTypeEnum.aiBot: 'ai_bot',
  MessagesPageDtoOutputMessagesInnerSenderTypeEnum.staff: 'staff',
  MessagesPageDtoOutputMessagesInnerSenderTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MessagesPageDtoOutputMessagesInnerTypeEnumEnumMap = {
  MessagesPageDtoOutputMessagesInnerTypeEnum.text: 'text',
  MessagesPageDtoOutputMessagesInnerTypeEnum.image: 'image',
  MessagesPageDtoOutputMessagesInnerTypeEnum.audio: 'audio',
  MessagesPageDtoOutputMessagesInnerTypeEnum.document: 'document',
  MessagesPageDtoOutputMessagesInnerTypeEnum.template: 'template',
  MessagesPageDtoOutputMessagesInnerTypeEnum.interactive: 'interactive',
  MessagesPageDtoOutputMessagesInnerTypeEnum.video: 'video',
  MessagesPageDtoOutputMessagesInnerTypeEnum.location: 'location',
  MessagesPageDtoOutputMessagesInnerTypeEnum.sticker: 'sticker',
  MessagesPageDtoOutputMessagesInnerTypeEnum.contacts: 'contacts',
  MessagesPageDtoOutputMessagesInnerTypeEnum.reaction: 'reaction',
  MessagesPageDtoOutputMessagesInnerTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MessagesPageDtoOutputMessagesInnerStatusEnumEnumMap = {
  MessagesPageDtoOutputMessagesInnerStatusEnum.sent: 'sent',
  MessagesPageDtoOutputMessagesInnerStatusEnum.delivered: 'delivered',
  MessagesPageDtoOutputMessagesInnerStatusEnum.read: 'read',
  MessagesPageDtoOutputMessagesInnerStatusEnum.failed: 'failed',
  MessagesPageDtoOutputMessagesInnerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MessagesPageDtoOutputMessagesInnerMediaCategoryEnumEnumMap = {
  MessagesPageDtoOutputMessagesInnerMediaCategoryEnum.inspiration:
      'inspiration',
  MessagesPageDtoOutputMessagesInnerMediaCategoryEnum.verification:
      'verification',
  MessagesPageDtoOutputMessagesInnerMediaCategoryEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
