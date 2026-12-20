// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parked_questions_dto_output_questions_inner_answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParkedQuestionsDtoOutputQuestionsInnerAnswer
_$ParkedQuestionsDtoOutputQuestionsInnerAnswerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ParkedQuestionsDtoOutputQuestionsInnerAnswer', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['text', 'at', 'byName']);
  final val = ParkedQuestionsDtoOutputQuestionsInnerAnswer(
    text: $checkedConvert('text', (v) => v as String),
    at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
    byName: $checkedConvert('byName', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ParkedQuestionsDtoOutputQuestionsInnerAnswerToJson(
  ParkedQuestionsDtoOutputQuestionsInnerAnswer instance,
) => <String, dynamic>{
  'text': instance.text,
  'at': instance.at.toIso8601String(),
  'byName': instance.byName,
};
