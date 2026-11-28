// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_with_template_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartWithTemplateResultDtoOutput _$StartWithTemplateResultDtoOutputFromJson(
  Map<String, dynamic> json,
) =>
    $checkedCreate('StartWithTemplateResultDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['conversationId', 'message']);
      final val = StartWithTemplateResultDtoOutput(
        conversationId: $checkedConvert('conversationId', (v) => v as String),
        message: $checkedConvert(
          'message',
          (v) => MessagesPageDtoOutputMessagesInner.fromJson(
            v as Map<String, dynamic>,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StartWithTemplateResultDtoOutputToJson(
  StartWithTemplateResultDtoOutput instance,
) => <String, dynamic>{
  'conversationId': instance.conversationId,
  'message': instance.message.toJson(),
};
