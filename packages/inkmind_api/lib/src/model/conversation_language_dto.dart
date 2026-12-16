//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'conversation_language_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConversationLanguageDto {
  /// Returns a new [ConversationLanguageDto] instance.
  ConversationLanguageDto({

    required  this.language,
  });

  @JsonKey(
    
    name: r'language',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ConversationLanguageDtoLanguageEnum.unknownDefaultOpenApi,
  )


  final ConversationLanguageDtoLanguageEnum language;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConversationLanguageDto &&
      other.language == language;

    @override
    int get hashCode =>
        language.hashCode;

  factory ConversationLanguageDto.fromJson(Map<String, dynamic> json) => _$ConversationLanguageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationLanguageDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ConversationLanguageDtoLanguageEnum {
@JsonValue(r'he')
he(r'he'),
@JsonValue(r'en')
en(r'en'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationLanguageDtoLanguageEnum(this.value);

final String value;

@override
String toString() => value;
}


