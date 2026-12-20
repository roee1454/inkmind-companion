//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/answer_parked_question_dto_save_as_faq.dart';
import 'package:json_annotation/json_annotation.dart';

part 'answer_parked_question_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnswerParkedQuestionDto {
  /// Returns a new [AnswerParkedQuestionDto] instance.
  AnswerParkedQuestionDto({

    required  this.text,

     this.clientId,

     this.saveAsFaq,
  });

  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;



  @JsonKey(
    
    name: r'clientId',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;



  @JsonKey(
    
    name: r'saveAsFaq',
    required: false,
    includeIfNull: false,
  )


  final AnswerParkedQuestionDtoSaveAsFaq? saveAsFaq;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AnswerParkedQuestionDto &&
      other.text == text &&
      other.clientId == clientId &&
      other.saveAsFaq == saveAsFaq;

    @override
    int get hashCode =>
        text.hashCode +
        clientId.hashCode +
        saveAsFaq.hashCode;

  factory AnswerParkedQuestionDto.fromJson(Map<String, dynamic> json) => _$AnswerParkedQuestionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AnswerParkedQuestionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

