// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMessageDto _$SendMessageDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SendMessageDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['body']);
      final val = SendMessageDto(
        body: $checkedConvert('body', (v) => v as String),
        replyToWamid: $checkedConvert('replyToWamid', (v) => v as String?),
        clientId: $checkedConvert('clientId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SendMessageDtoToJson(SendMessageDto instance) =>
    <String, dynamic>{
      'body': instance.body,
      'replyToWamid': ?instance.replyToWamid,
      'clientId': ?instance.clientId,
    };
