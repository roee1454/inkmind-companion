//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'use_wording_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UseWordingDto {
  /// Returns a new [UseWordingDto] instance.
  UseWordingDto({

    required  this.templateKey,

     this.language,

    required  this.wordingId,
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
  unknownEnumValue: UseWordingDtoLanguageEnum.unknownDefaultOpenApi,
  )


  final UseWordingDtoLanguageEnum? language;



  @JsonKey(
    
    name: r'wordingId',
    required: true,
    includeIfNull: true,
  )


  final String? wordingId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UseWordingDto &&
      other.templateKey == templateKey &&
      other.language == language &&
      other.wordingId == wordingId;

    @override
    int get hashCode =>
        templateKey.hashCode +
        language.hashCode +
        (wordingId == null ? 0 : wordingId.hashCode);

  factory UseWordingDto.fromJson(Map<String, dynamic> json) => _$UseWordingDtoFromJson(json);

  Map<String, dynamic> toJson() => _$UseWordingDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum UseWordingDtoLanguageEnum {
@JsonValue(r'he')
he(r'he'),
@JsonValue(r'en')
en(r'en'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const UseWordingDtoLanguageEnum(this.value);

final String value;

@override
String toString() => value;
}


