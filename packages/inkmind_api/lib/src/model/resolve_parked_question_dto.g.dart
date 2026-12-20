// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resolve_parked_question_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResolveParkedQuestionDto _$ResolveParkedQuestionDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ResolveParkedQuestionDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['how']);
  final val = ResolveParkedQuestionDto(
    how: $checkedConvert(
      'how',
      (v) => $enumDecode(
        _$ResolveParkedQuestionDtoHowEnumEnumMap,
        v,
        unknownValue: ResolveParkedQuestionDtoHowEnum.unknownDefaultOpenApi,
      ),
    ),
    messageId: $checkedConvert('messageId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ResolveParkedQuestionDtoToJson(
  ResolveParkedQuestionDto instance,
) => <String, dynamic>{
  'how': _$ResolveParkedQuestionDtoHowEnumEnumMap[instance.how]!,
  'messageId': ?instance.messageId,
};

const _$ResolveParkedQuestionDtoHowEnumEnumMap = {
  ResolveParkedQuestionDtoHowEnum.answeredInChat: 'answered_in_chat',
  ResolveParkedQuestionDtoHowEnum.notNeeded: 'not_needed',
  ResolveParkedQuestionDtoHowEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
