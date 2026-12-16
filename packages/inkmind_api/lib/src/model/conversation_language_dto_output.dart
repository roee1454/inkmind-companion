//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'conversation_language_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConversationLanguageDtoOutput {
  /// Returns a new [ConversationLanguageDtoOutput] instance.
  ConversationLanguageDtoOutput({

    required  this.language,
  });

  @JsonKey(
    
    name: r'language',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ConversationLanguageDtoOutputLanguageEnum.unknownDefaultOpenApi,
  )


  final ConversationLanguageDtoOutputLanguageEnum language;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ConversationLanguageDtoOutput &&
      other.language == language;

    @override
    int get hashCode =>
        language.hashCode;

  factory ConversationLanguageDtoOutput.fromJson(Map<String, dynamic> json) => _$ConversationLanguageDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationLanguageDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum ConversationLanguageDtoOutputLanguageEnum {
@JsonValue(r'he')
he(r'he'),
@JsonValue(r'en')
en(r'en'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const ConversationLanguageDtoOutputLanguageEnum(this.value);

final String value;

@override
String toString() => value;
}


