// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_dto_output_quoted.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageDtoOutputQuoted _$MessageDtoOutputQuotedFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MessageDtoOutputQuoted', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'senderType', 'senderStaffName', 'type', 'body'],
  );
  final val = MessageDtoOutputQuoted(
    id: $checkedConvert('id', (v) => v as String),
    senderType: $checkedConvert(
      'senderType',
      (v) => $enumDecode(
        _$MessageDtoOutputQuotedSenderTypeEnumEnumMap,
        v,
        unknownValue:
            MessageDtoOutputQuotedSenderTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    senderStaffName: $checkedConvert('senderStaffName', (v) => v as String?),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$MessageDtoOutputQuotedTypeEnumEnumMap,
        v,
        unknownValue: MessageDtoOutputQuotedTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    body: $checkedConvert('body', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$MessageDtoOutputQuotedToJson(
  MessageDtoOutputQuoted instance,
) => <String, dynamic>{
  'id': instance.id,
  'senderType':
      _$MessageDtoOutputQuotedSenderTypeEnumEnumMap[instance.senderType]!,
  'senderStaffName': instance.senderStaffName,
  'type': _$MessageDtoOutputQuotedTypeEnumEnumMap[instance.type]!,
  'body': instance.body,
};

const _$MessageDtoOutputQuotedSenderTypeEnumEnumMap = {
  MessageDtoOutputQuotedSenderTypeEnum.customer: 'customer',
  MessageDtoOutputQuotedSenderTypeEnum.aiBot: 'ai_bot',
  MessageDtoOutputQuotedSenderTypeEnum.staff: 'staff',
  MessageDtoOutputQuotedSenderTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$MessageDtoOutputQuotedTypeEnumEnumMap = {
  MessageDtoOutputQuotedTypeEnum.text: 'text',
  MessageDtoOutputQuotedTypeEnum.image: 'image',
  MessageDtoOutputQuotedTypeEnum.audio: 'audio',
  MessageDtoOutputQuotedTypeEnum.document: 'document',
  MessageDtoOutputQuotedTypeEnum.template: 'template',
  MessageDtoOutputQuotedTypeEnum.interactive: 'interactive',
  MessageDtoOutputQuotedTypeEnum.video: 'video',
  MessageDtoOutputQuotedTypeEnum.location: 'location',
  MessageDtoOutputQuotedTypeEnum.sticker: 'sticker',
  MessageDtoOutputQuotedTypeEnum.contacts: 'contacts',
  MessageDtoOutputQuotedTypeEnum.reaction: 'reaction',
  MessageDtoOutputQuotedTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
