//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'resolve_parked_question_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResolveParkedQuestionDto {
  /// Returns a new [ResolveParkedQuestionDto] instance.
  ResolveParkedQuestionDto({

    required  this.how,

     this.messageId,
  });

  @JsonKey(
    
    name: r'how',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ResolveParkedQuestionDtoHowEnum.unknownDefaultOpenApi,
  )


  final ResolveParkedQuestionDtoHowEnum how;



  @JsonKey(
    
    name: r'messageId',
    required: false,
    includeIfNull: false,
  )


  final String? messageId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ResolveParkedQuestionDto &&
      other.how == how &&
      other.messageId == messageId;

    @override
    int get hashCode =>
        how.hashCode +
        messageId.hashCode;

  factory ResolveParkedQuestionDto.fromJson(Map<String, dynamic> json) => _$ResolveParkedQuestionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ResolveParkedQuestionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ResolveParkedQuestionDtoHowEnum {
@JsonValue(r'answered_in_chat')
answeredInChat(r'answered_in_chat'),
@JsonValue(r'not_needed')
notNeeded(r'not_needed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ResolveParkedQuestionDtoHowEnum(this.value);

final String value;

@override
String toString() => value;
}


