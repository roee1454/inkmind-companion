// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parked_questions_dto_output_questions_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParkedQuestionsDtoOutputQuestionsInner
_$ParkedQuestionsDtoOutputQuestionsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ParkedQuestionsDtoOutputQuestionsInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'conversationId',
          'customerId',
          'customerName',
          'topic',
          'question',
          'customerWords',
          'messageId',
          'state',
          'askCount',
          'createdAt',
          'lastAskedAt',
          'request',
          'windowExpiresAt',
          'language',
          'answer',
        ],
      );
      final val = ParkedQuestionsDtoOutputQuestionsInner(
        id: $checkedConvert('id', (v) => v as String),
        conversationId: $checkedConvert('conversationId', (v) => v as String),
        customerId: $checkedConvert('customerId', (v) => v as String),
        customerName: $checkedConvert('customerName', (v) => v as String?),
        topic: $checkedConvert(
          'topic',
          (v) => $enumDecode(
            _$ParkedQuestionsDtoOutputQuestionsInnerTopicEnumEnumMap,
            v,
            unknownValue: ParkedQuestionsDtoOutputQuestionsInnerTopicEnum
                .unknownDefaultOpenApi,
          ),
        ),
        question: $checkedConvert('question', (v) => v as String),
        customerWords: $checkedConvert('customerWords', (v) => v as String?),
        messageId: $checkedConvert('messageId', (v) => v as String?),
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(
            _$ParkedQuestionsDtoOutputQuestionsInnerStateEnumEnumMap,
            v,
            unknownValue: ParkedQuestionsDtoOutputQuestionsInnerStateEnum
                .unknownDefaultOpenApi,
          ),
        ),
        askCount: $checkedConvert('askCount', (v) => (v as num).toInt()),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        lastAskedAt: $checkedConvert(
          'lastAskedAt',
          (v) => DateTime.parse(v as String),
        ),
        request: $checkedConvert(
          'request',
          (v) => v == null
              ? null
              : ParkedQuestionsDtoOutputQuestionsInnerRequest.fromJson(
                  v as Map<String, dynamic>,
                ),
        ),
        windowExpiresAt: $checkedConvert(
          'windowExpiresAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        language: $checkedConvert(
          'language',
          (v) => $enumDecode(
            _$ParkedQuestionsDtoOutputQuestionsInnerLanguageEnumEnumMap,
            v,
            unknownValue: ParkedQuestionsDtoOutputQuestionsInnerLanguageEnum
                .unknownDefaultOpenApi,
          ),
        ),
        answer: $checkedConvert(
          'answer',
          (v) => v == null
              ? null
              : ParkedQuestionsDtoOutputQuestionsInnerAnswer.fromJson(
                  v as Map<String, dynamic>,
                ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ParkedQuestionsDtoOutputQuestionsInnerToJson(
  ParkedQuestionsDtoOutputQuestionsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'conversationId': instance.conversationId,
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'topic':
      _$ParkedQuestionsDtoOutputQuestionsInnerTopicEnumEnumMap[instance.topic]!,
  'question': instance.question,
  'customerWords': instance.customerWords,
  'messageId': instance.messageId,
  'state':
      _$ParkedQuestionsDtoOutputQuestionsInnerStateEnumEnumMap[instance.state]!,
  'askCount': instance.askCount,
  'createdAt': instance.createdAt.toIso8601String(),
  'lastAskedAt': instance.lastAskedAt.toIso8601String(),
  'request': instance.request?.toJson(),
  'windowExpiresAt': instance.windowExpiresAt?.toIso8601String(),
  'language':
      _$ParkedQuestionsDtoOutputQuestionsInnerLanguageEnumEnumMap[instance
          .language]!,
  'answer': instance.answer?.toJson(),
};

const _$ParkedQuestionsDtoOutputQuestionsInnerTopicEnumEnumMap = {
  ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.parking: 'parking',
  ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.whatToBring: 'what_to_bring',
  ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.locationAccess:
      'location_access',
  ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.studioPolicy: 'studio_policy',
  ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.aftercare: 'aftercare',
  ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.artist: 'artist',
  ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.other: 'other',
  ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ParkedQuestionsDtoOutputQuestionsInnerStateEnumEnumMap = {
  ParkedQuestionsDtoOutputQuestionsInnerStateEnum.open: 'open',
  ParkedQuestionsDtoOutputQuestionsInnerStateEnum.reminded: 'reminded',
  ParkedQuestionsDtoOutputQuestionsInnerStateEnum.escalated: 'escalated',
  ParkedQuestionsDtoOutputQuestionsInnerStateEnum.answered: 'answered',
  ParkedQuestionsDtoOutputQuestionsInnerStateEnum.resolved: 'resolved',
  ParkedQuestionsDtoOutputQuestionsInnerStateEnum.cancelled: 'cancelled',
  ParkedQuestionsDtoOutputQuestionsInnerStateEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ParkedQuestionsDtoOutputQuestionsInnerLanguageEnumEnumMap = {
  ParkedQuestionsDtoOutputQuestionsInnerLanguageEnum.he: 'he',
  ParkedQuestionsDtoOutputQuestionsInnerLanguageEnum.en: 'en',
  ParkedQuestionsDtoOutputQuestionsInnerLanguageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
