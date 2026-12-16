// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMessageDto _$SendMessageDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SendMessageDto', json, ($checkedConvert) {
      final val = SendMessageDto(
        body: $checkedConvert('body', (v) => v as String?),
        replyToWamid: $checkedConvert('replyToWamid', (v) => v as String?),
        mediaData: $checkedConvert(
          'mediaData',
          (v) => v == null
              ? null
              : SendMessageDtoMediaData.fromJson(v as Map<String, dynamic>),
        ),
        clientId: $checkedConvert('clientId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SendMessageDtoToJson(SendMessageDto instance) =>
    <String, dynamic>{
      'body': ?instance.body,
      'replyToWamid': ?instance.replyToWamid,
      'mediaData': ?instance.mediaData?.toJson(),
      'clientId': ?instance.clientId,
    };
