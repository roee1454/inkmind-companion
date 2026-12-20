// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parked_questions_dto_output_questions_inner_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParkedQuestionsDtoOutputQuestionsInnerRequest
_$ParkedQuestionsDtoOutputQuestionsInnerRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ParkedQuestionsDtoOutputQuestionsInnerRequest', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['id', 'state', 'kind', 'artistName']);
  final val = ParkedQuestionsDtoOutputQuestionsInnerRequest(
    id: $checkedConvert('id', (v) => v as String),
    state: $checkedConvert('state', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecodeNullable(
        _$ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnumEnumMap,
        v,
        unknownValue: ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum
            .unknownDefaultOpenApi,
      ),
    ),
    artistName: $checkedConvert('artistName', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ParkedQuestionsDtoOutputQuestionsInnerRequestToJson(
  ParkedQuestionsDtoOutputQuestionsInnerRequest instance,
) => <String, dynamic>{
  'id': instance.id,
  'state': instance.state,
  'kind':
      _$ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnumEnumMap[instance
          .kind],
  'artistName': instance.artistName,
};

const _$ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnumEnumMap = {
  ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum.consultation:
      'consultation',
  ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum.session: 'session',
  ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum.touchUp: 'touch_up',
  ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
