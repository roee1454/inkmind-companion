//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/parked_questions_dto_output_questions_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'parked_questions_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ParkedQuestionsDtoOutput {
  /// Returns a new [ParkedQuestionsDtoOutput] instance.
  ParkedQuestionsDtoOutput({

    required  this.questions,
  });

  @JsonKey(
    
    name: r'questions',
    required: true,
    includeIfNull: false,
  )


  final List<ParkedQuestionsDtoOutputQuestionsInner> questions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ParkedQuestionsDtoOutput &&
      other.questions == questions;

    @override
    int get hashCode =>
        questions.hashCode;

  factory ParkedQuestionsDtoOutput.fromJson(Map<String, dynamic> json) => _$ParkedQuestionsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ParkedQuestionsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

