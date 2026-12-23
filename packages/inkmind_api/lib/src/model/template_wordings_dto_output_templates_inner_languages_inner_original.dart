//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'template_wordings_dto_output_templates_inner_languages_inner_original.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal {
  /// Returns a new [TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal] instance.
  TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal({

    required  this.body,

    required  this.approved,
  });

  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



  @JsonKey(
    
    name: r'approved',
    required: true,
    includeIfNull: false,
  )


  final bool approved;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal &&
      other.body == body &&
      other.approved == approved;

    @override
    int get hashCode =>
        body.hashCode +
        approved.hashCode;

  factory TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginal.fromJson(Map<String, dynamic> json) => _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginalFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateWordingsDtoOutputTemplatesInnerLanguagesInnerOriginalToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

