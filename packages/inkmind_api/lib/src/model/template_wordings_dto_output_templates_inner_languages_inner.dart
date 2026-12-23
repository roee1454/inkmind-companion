//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_languages_inner_original.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_languages_inner_wordings_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_wordings_dto_output_templates_inner_languages_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateWordingsDtoOutputTemplatesInnerLanguagesInner {
  /// Returns a new [TemplateWordingsDtoOutputTemplatesInnerLanguagesInner] instance.
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInner({

    required  this.language,

    required  this.original,

    required  this.sent,

    required  this.wordings,
  });

  @JsonKey(
    
    name: r'language',
    required: true,
    includeIfNull: false,
  unknownEnumValue: TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnum.unknownDefaultOpenApi,
  )


  final TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnum language;



  @JsonKey(
    
    name: r'original',
    required: true,
    includeIfNull: true,
  )


  final TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal? original;



  @JsonKey(
    
    name: r'sent',
    required: true,
    includeIfNull: false,
  unknownEnumValue: TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum.unknownDefaultOpenApi,
  )


  final TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum sent;



  @JsonKey(
    
    name: r'wordings',
    required: true,
    includeIfNull: false,
  )


  final List<TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerWordingsInner> wordings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateWordingsDtoOutputTemplatesInnerLanguagesInner &&
      other.language == language &&
      other.original == original &&
      other.sent == sent &&
      other.wordings == wordings;

    @override
    int get hashCode =>
        language.hashCode +
        (original == null ? 0 : original.hashCode) +
        sent.hashCode +
        wordings.hashCode;

  factory TemplateWordingsDtoOutputTemplatesInnerLanguagesInner.fromJson(Map<String, dynamic> json) => _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnum {
@JsonValue(r'he')
he(r'he'),
@JsonValue(r'en')
en(r'en'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerLanguageEnum(this.value);

final String value;

@override
String toString() => value;
}



enum TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum {
@JsonValue(r'original')
original(r'original'),
@JsonValue(r'wording')
wording(r'wording'),
@JsonValue(r'none')
none(r'none'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerSentEnum(this.value);

final String value;

@override
String toString() => value;
}


