//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'parked_questions_dto_output_questions_inner_answer.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ParkedQuestionsDtoOutputQuestionsInnerAnswer {
  /// Returns a new [ParkedQuestionsDtoOutputQuestionsInnerAnswer] instance.
  ParkedQuestionsDtoOutputQuestionsInnerAnswer({

    required  this.text,

    required  this.at,

    required  this.byName,
  });

  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;



  @JsonKey(
    
    name: r'at',
    required: true,
    includeIfNull: false,
  )


  final DateTime at;



  @JsonKey(
    
    name: r'byName',
    required: true,
    includeIfNull: true,
  )


  final String? byName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ParkedQuestionsDtoOutputQuestionsInnerAnswer &&
      other.text == text &&
      other.at == at &&
      other.byName == byName;

    @override
    int get hashCode =>
        text.hashCode +
        at.hashCode +
        (byName == null ? 0 : byName.hashCode);

  factory ParkedQuestionsDtoOutputQuestionsInnerAnswer.fromJson(Map<String, dynamic> json) => _$ParkedQuestionsDtoOutputQuestionsInnerAnswerFromJson(json);

  Map<String, dynamic> toJson() => _$ParkedQuestionsDtoOutputQuestionsInnerAnswerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

