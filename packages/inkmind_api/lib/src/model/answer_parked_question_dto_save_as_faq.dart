//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'answer_parked_question_dto_save_as_faq.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnswerParkedQuestionDtoSaveAsFaq {
  /// Returns a new [AnswerParkedQuestionDtoSaveAsFaq] instance.
  AnswerParkedQuestionDtoSaveAsFaq({

    required  this.question,
  });

  @JsonKey(
    
    name: r'question',
    required: true,
    includeIfNull: false,
  )


  final String question;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnswerParkedQuestionDtoSaveAsFaq &&
      other.question == question;

    @override
    int get hashCode =>
        question.hashCode;

  factory AnswerParkedQuestionDtoSaveAsFaq.fromJson(Map<String, dynamic> json) => _$AnswerParkedQuestionDtoSaveAsFaqFromJson(json);

  Map<String, dynamic> toJson() => _$AnswerParkedQuestionDtoSaveAsFaqToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

