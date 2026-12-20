//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/parked_questions_dto_output_questions_inner_answer.dart';
import 'package:inkmind_api/src/model/parked_questions_dto_output_questions_inner_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'parked_questions_dto_output_questions_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ParkedQuestionsDtoOutputQuestionsInner {
  /// Returns a new [ParkedQuestionsDtoOutputQuestionsInner] instance.
  ParkedQuestionsDtoOutputQuestionsInner({

    required  this.id,

    required  this.conversationId,

    required  this.customerId,

    required  this.customerName,

    required  this.topic,

    required  this.question,

    required  this.customerWords,

    required  this.messageId,

    required  this.state,

    required  this.askCount,

    required  this.createdAt,

    required  this.lastAskedAt,

    required  this.request,

    required  this.windowExpiresAt,

    required  this.language,

    required  this.answer,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'conversationId',
    required: true,
    includeIfNull: false,
  )


  final String conversationId;



  @JsonKey(
    
    name: r'customerId',
    required: true,
    includeIfNull: false,
  )


  final String customerId;



  @JsonKey(
    
    name: r'customerName',
    required: true,
    includeIfNull: true,
  )


  final String? customerName;



  @JsonKey(
    
    name: r'topic',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ParkedQuestionsDtoOutputQuestionsInnerTopicEnum.unknownDefaultOpenApi,
  )


  final ParkedQuestionsDtoOutputQuestionsInnerTopicEnum topic;



  @JsonKey(
    
    name: r'question',
    required: true,
    includeIfNull: false,
  )


  final String question;



  @JsonKey(
    
    name: r'customerWords',
    required: true,
    includeIfNull: true,
  )


  final String? customerWords;



  @JsonKey(
    
    name: r'messageId',
    required: true,
    includeIfNull: true,
  )


  final String? messageId;



  @JsonKey(
    
    name: r'state',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ParkedQuestionsDtoOutputQuestionsInnerStateEnum.unknownDefaultOpenApi,
  )


  final ParkedQuestionsDtoOutputQuestionsInnerStateEnum state;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'askCount',
    required: true,
    includeIfNull: false,
  )


  final int askCount;



  @JsonKey(
    
    name: r'createdAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime createdAt;



  @JsonKey(
    
    name: r'lastAskedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime lastAskedAt;



  @JsonKey(
    
    name: r'request',
    required: true,
    includeIfNull: true,
  )


  final ParkedQuestionsDtoOutputQuestionsInnerRequest? request;



  @JsonKey(
    
    name: r'windowExpiresAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? windowExpiresAt;



  @JsonKey(
    
    name: r'language',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ParkedQuestionsDtoOutputQuestionsInnerLanguageEnum.unknownDefaultOpenApi,
  )


  final ParkedQuestionsDtoOutputQuestionsInnerLanguageEnum language;



  @JsonKey(
    
    name: r'answer',
    required: true,
    includeIfNull: true,
  )


  final ParkedQuestionsDtoOutputQuestionsInnerAnswer? answer;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ParkedQuestionsDtoOutputQuestionsInner &&
      other.id == id &&
      other.conversationId == conversationId &&
      other.customerId == customerId &&
      other.customerName == customerName &&
      other.topic == topic &&
      other.question == question &&
      other.customerWords == customerWords &&
      other.messageId == messageId &&
      other.state == state &&
      other.askCount == askCount &&
      other.createdAt == createdAt &&
      other.lastAskedAt == lastAskedAt &&
      other.request == request &&
      other.windowExpiresAt == windowExpiresAt &&
      other.language == language &&
      other.answer == answer;

    @override
    int get hashCode =>
        id.hashCode +
        conversationId.hashCode +
        customerId.hashCode +
        (customerName == null ? 0 : customerName.hashCode) +
        topic.hashCode +
        question.hashCode +
        (customerWords == null ? 0 : customerWords.hashCode) +
        (messageId == null ? 0 : messageId.hashCode) +
        state.hashCode +
        askCount.hashCode +
        createdAt.hashCode +
        lastAskedAt.hashCode +
        (request == null ? 0 : request.hashCode) +
        (windowExpiresAt == null ? 0 : windowExpiresAt.hashCode) +
        language.hashCode +
        (answer == null ? 0 : answer.hashCode);

  factory ParkedQuestionsDtoOutputQuestionsInner.fromJson(Map<String, dynamic> json) => _$ParkedQuestionsDtoOutputQuestionsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$ParkedQuestionsDtoOutputQuestionsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ParkedQuestionsDtoOutputQuestionsInnerTopicEnum {
@JsonValue(r'parking')
parking(r'parking'),
@JsonValue(r'what_to_bring')
whatToBring(r'what_to_bring'),
@JsonValue(r'location_access')
locationAccess(r'location_access'),
@JsonValue(r'studio_policy')
studioPolicy(r'studio_policy'),
@JsonValue(r'aftercare')
aftercare(r'aftercare'),
@JsonValue(r'artist')
artist(r'artist'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ParkedQuestionsDtoOutputQuestionsInnerTopicEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ParkedQuestionsDtoOutputQuestionsInnerStateEnum {
@JsonValue(r'open')
open(r'open'),
@JsonValue(r'reminded')
reminded(r'reminded'),
@JsonValue(r'escalated')
escalated(r'escalated'),
@JsonValue(r'answered')
answered(r'answered'),
@JsonValue(r'resolved')
resolved(r'resolved'),
@JsonValue(r'cancelled')
cancelled(r'cancelled'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ParkedQuestionsDtoOutputQuestionsInnerStateEnum(this.value);

final String value;

@override
String toString() => value;
}



enum ParkedQuestionsDtoOutputQuestionsInnerLanguageEnum {
@JsonValue(r'he')
he(r'he'),
@JsonValue(r'en')
en(r'en'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ParkedQuestionsDtoOutputQuestionsInnerLanguageEnum(this.value);

final String value;

@override
String toString() => value;
}


