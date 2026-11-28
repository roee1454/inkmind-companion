// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_dto_media_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMessageDtoMediaData _$SendMessageDtoMediaDataFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SendMessageDtoMediaData', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['base64', 'filename', 'mimeType']);
  final val = SendMessageDtoMediaData(
    base64: $checkedConvert('base64', (v) => v as String),
    filename: $checkedConvert('filename', (v) => v as String),
    mimeType: $checkedConvert('mimeType', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$SendMessageDtoMediaDataToJson(
  SendMessageDtoMediaData instance,
) => <String, dynamic>{
  'base64': instance.base64,
  'filename': instance.filename,
  'mimeType': instance.mimeType,
};
