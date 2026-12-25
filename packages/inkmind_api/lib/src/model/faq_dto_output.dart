//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/faq_dto_output_location.dart';
import 'package:json_annotation/json_annotation.dart';

part 'faq_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FaqDtoOutput {
  /// Returns a new [FaqDtoOutput] instance.
  FaqDtoOutput({

    required  this.id,

    required  this.question,

    required  this.answer,

     this.location,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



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



          // absent from a server older than this client
  @JsonKey(
    
    name: r'location',
    required: false,
    includeIfNull: false,
  )


  final FaqDtoOutputLocation? location;




    @override
    bool operator ==(Object other) => identical(this, other) || other is FaqDtoOutput &&
      other.id == id &&
      other.question == question &&
      other.answer == answer &&
      other.location == location;

    @override
    int get hashCode =>
        id.hashCode +
        question.hashCode +
        answer.hashCode +
        (location == null ? 0 : location.hashCode);

  factory FaqDtoOutput.fromJson(Map<String, dynamic> json) => _$FaqDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$FaqDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

