//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/faq_input_dto_location.dart';
import 'package:json_annotation/json_annotation.dart';

part 'faq_input_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FaqInputDto {
  /// Returns a new [FaqInputDto] instance.
  FaqInputDto({

    required  this.question,

    required  this.answer,

     this.location,
  });

  @JsonKey(
    
    name: r'question',
    required: true,
    includeIfNull: false,
  )


  final String question;



  @JsonKey(
    
    name: r'answer',
    required: true,
    includeIfNull: false,
  )


  final String answer;



  @JsonKey(
    
    name: r'location',
    required: false,
    includeIfNull: false,
  )


  final FaqInputDtoLocation? location;




    @override
    bool operator ==(Object other) => identical(this, other) || other is FaqInputDto &&
      other.question == question &&
      other.answer == answer &&
      other.location == location;

    @override
    int get hashCode =>
        question.hashCode +
        answer.hashCode +
        (location == null ? 0 : location.hashCode);

  factory FaqInputDto.fromJson(Map<String, dynamic> json) => _$FaqInputDtoFromJson(json);

  Map<String, dynamic> toJson() => _$FaqInputDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

