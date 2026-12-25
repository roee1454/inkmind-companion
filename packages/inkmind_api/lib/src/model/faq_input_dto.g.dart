// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'faq_input_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FaqInputDto _$FaqInputDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('FaqInputDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['question', 'answer']);
      final val = FaqInputDto(
        question: $checkedConvert('question', (v) => v as String),
        answer: $checkedConvert('answer', (v) => v as String),
        location: $checkedConvert(
          'location',
          (v) => v == null
              ? null
              : FaqInputDtoLocation.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$FaqInputDtoToJson(FaqInputDto instance) =>
    <String, dynamic>{
      'question': instance.question,
      'answer': instance.answer,
      'location': ?instance.location?.toJson(),
    };
