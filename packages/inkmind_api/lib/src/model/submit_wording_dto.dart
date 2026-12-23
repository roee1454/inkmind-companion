//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'submit_wording_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SubmitWordingDto {
  /// Returns a new [SubmitWordingDto] instance.
  SubmitWordingDto({

    required  this.templateKey,

     this.language,

    required  this.body,
  });

  @JsonKey(
    
    name: r'templateKey',
    required: true,
    includeIfNull: false,
  )


  final String templateKey;



  @JsonKey(
    
    name: r'language',
    required: false,
    includeIfNull: false,
  unknownEnumValue: SubmitWordingDtoLanguageEnum.unknownDefaultOpenApi,
  )


  final SubmitWordingDtoLanguageEnum? language;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SubmitWordingDto &&
      other.templateKey == templateKey &&
      other.language == language &&
      other.body == body;

    @override
    int get hashCode =>
        templateKey.hashCode +
        language.hashCode +
        body.hashCode;

  factory SubmitWordingDto.fromJson(Map<String, dynamic> json) => _$SubmitWordingDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SubmitWordingDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum SubmitWordingDtoLanguageEnum {
@JsonValue(r'he')
he(r'he'),
@JsonValue(r'en')
en(r'en'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const SubmitWordingDtoLanguageEnum(this.value);

final String value;

@override
String toString() => value;
}


