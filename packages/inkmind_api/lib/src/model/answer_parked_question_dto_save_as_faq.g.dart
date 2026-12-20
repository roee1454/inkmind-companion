// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'answer_parked_question_dto_save_as_faq.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnswerParkedQuestionDtoSaveAsFaq _$AnswerParkedQuestionDtoSaveAsFaqFromJson(
  Map<String, dynamic> json,
) =>
    $checkedCreate('AnswerParkedQuestionDtoSaveAsFaq', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['question']);
      final val = AnswerParkedQuestionDtoSaveAsFaq(
        question: $checkedConvert('question', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AnswerParkedQuestionDtoSaveAsFaqToJson(
  AnswerParkedQuestionDtoSaveAsFaq instance,
) => <String, dynamic>{'question': instance.question};
