// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FaqDtoOutput _$FaqDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('FaqDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'question', 'answer']);
      final val = FaqDtoOutput(
        id: $checkedConvert('id', (v) => v as String),
        question: $checkedConvert('question', (v) => v as String),
        answer: $checkedConvert('answer', (v) => v as String),
        location: $checkedConvert(
          'location',
          (v) => v == null
              ? null
              : FaqDtoOutputLocation.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$FaqDtoOutputToJson(FaqDtoOutput instance) =>
    <String, dynamic>{
      'id': instance.id,
      'question': instance.question,
      'answer': instance.answer,
      'location': ?instance.location?.toJson(),
    };
