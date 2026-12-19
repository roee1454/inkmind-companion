// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_cards_dto_output_cards_inner_health_answers_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardsDtoOutputCardsInnerHealthAnswersInner
_$BotCardsDtoOutputCardsInnerHealthAnswersInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardsDtoOutputCardsInnerHealthAnswersInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['question', 'answer', 'alert']);
  final val = BotCardsDtoOutputCardsInnerHealthAnswersInner(
    question: $checkedConvert('question', (v) => v as String),
    answer: $checkedConvert('answer', (v) => v as String),
    alert: $checkedConvert('alert', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BotCardsDtoOutputCardsInnerHealthAnswersInnerToJson(
  BotCardsDtoOutputCardsInnerHealthAnswersInner instance,
) => <String, dynamic>{
  'question': instance.question,
  'answer': instance.answer,
  'alert': instance.alert,
};
