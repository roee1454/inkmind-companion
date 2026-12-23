//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'template_wordings_dto_output_templates_inner_variables_inner_example.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample {
  /// Returns a new [TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample] instance.
  TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample({

    required  this.he,

    required  this.en,
  });

  @JsonKey(
    
    name: r'he',
    required: true,
    includeIfNull: false,
  )


  final String he;



  @JsonKey(
    
    name: r'en',
    required: true,
    includeIfNull: false,
  )


  final String en;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample &&
      other.he == he &&
      other.en == en;

    @override
    int get hashCode =>
        he.hashCode +
        en.hashCode;

  factory TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample.fromJson(Map<String, dynamic> json) => _$TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExampleFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExampleToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

