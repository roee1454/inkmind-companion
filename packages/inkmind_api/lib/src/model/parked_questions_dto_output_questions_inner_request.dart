//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'parked_questions_dto_output_questions_inner_request.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ParkedQuestionsDtoOutputQuestionsInnerRequest {
  /// Returns a new [ParkedQuestionsDtoOutputQuestionsInnerRequest] instance.
  ParkedQuestionsDtoOutputQuestionsInnerRequest({

    required  this.id,

    required  this.state,

    required  this.kind,

    required  this.artistName,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'state',
    required: true,
    includeIfNull: false,
  )


  final String state;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: true,
  unknownEnumValue: ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum.unknownDefaultOpenApi,
  )


  final ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum? kind;



  @JsonKey(
    
    name: r'artistName',
    required: true,
    includeIfNull: true,
  )


  final String? artistName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ParkedQuestionsDtoOutputQuestionsInnerRequest &&
      other.id == id &&
      other.state == state &&
      other.kind == kind &&
      other.artistName == artistName;

    @override
    int get hashCode =>
        id.hashCode +
        state.hashCode +
        (kind == null ? 0 : kind.hashCode) +
        (artistName == null ? 0 : artistName.hashCode);

  factory ParkedQuestionsDtoOutputQuestionsInnerRequest.fromJson(Map<String, dynamic> json) => _$ParkedQuestionsDtoOutputQuestionsInnerRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ParkedQuestionsDtoOutputQuestionsInnerRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum {
@JsonValue(r'consultation')
consultation(r'consultation'),
@JsonValue(r'session')
session(r'session'),
@JsonValue(r'touch_up')
touchUp(r'touch_up'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ParkedQuestionsDtoOutputQuestionsInnerRequestKindEnum(this.value);

final String value;

@override
String toString() => value;
}


