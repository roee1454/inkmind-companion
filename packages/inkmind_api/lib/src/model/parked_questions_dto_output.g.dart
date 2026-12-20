// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parked_questions_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParkedQuestionsDtoOutput _$ParkedQuestionsDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ParkedQuestionsDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['questions']);
  final val = ParkedQuestionsDtoOutput(
    questions: $checkedConvert(
      'questions',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ParkedQuestionsDtoOutputQuestionsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ParkedQuestionsDtoOutputToJson(
  ParkedQuestionsDtoOutput instance,
) => <String, dynamic>{
  'questions': instance.questions.map((e) => e.toJson()).toList(),
};
