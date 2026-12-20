// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'answer_parked_question_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnswerParkedQuestionDto _$AnswerParkedQuestionDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnswerParkedQuestionDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['text']);
  final val = AnswerParkedQuestionDto(
    text: $checkedConvert('text', (v) => v as String),
    clientId: $checkedConvert('clientId', (v) => v as String?),
    saveAsFaq: $checkedConvert(
      'saveAsFaq',
      (v) => v == null
          ? null
          : AnswerParkedQuestionDtoSaveAsFaq.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$AnswerParkedQuestionDtoToJson(
  AnswerParkedQuestionDto instance,
) => <String, dynamic>{
  'text': instance.text,
  'clientId': ?instance.clientId,
  'saveAsFaq': ?instance.saveAsFaq?.toJson(),
};
