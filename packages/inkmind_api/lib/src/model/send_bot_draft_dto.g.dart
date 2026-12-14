// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_bot_draft_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendBotDraftDto _$SendBotDraftDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SendBotDraftDto', json, ($checkedConvert) {
      final val = SendBotDraftDto(
        text: $checkedConvert('text', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SendBotDraftDtoToJson(SendBotDraftDto instance) =>
    <String, dynamic>{'text': ?instance.text};
