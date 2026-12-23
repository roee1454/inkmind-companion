//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_variables_inner.dart';
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_languages_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_wordings_dto_output_templates_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateWordingsDtoOutputTemplatesInner {
  /// Returns a new [TemplateWordingsDtoOutputTemplatesInner] instance.
  TemplateWordingsDtoOutputTemplatesInner({

    required  this.key,

    required  this.label,

    required  this.description,

    required  this.step,

    required  this.variables,

    required  this.languages,
  });

  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: false,
  )


  final String description;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'step',
    required: true,
    includeIfNull: true,
  )


  final int? step;



  @JsonKey(
    
    name: r'variables',
    required: true,
    includeIfNull: false,
  )


  final List<TemplateWordingsDtoOutputTemplatesInnerVariablesInner> variables;



  @JsonKey(
    
    name: r'languages',
    required: true,
    includeIfNull: false,
  )


  final List<TemplateWordingsDtoOutputTemplatesInnerLanguagesInner> languages;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateWordingsDtoOutputTemplatesInner &&
      other.key == key &&
      other.label == label &&
      other.description == description &&
      other.step == step &&
      other.variables == variables &&
      other.languages == languages;

    @override
    int get hashCode =>
        key.hashCode +
        label.hashCode +
        description.hashCode +
        (step == null ? 0 : step.hashCode) +
        variables.hashCode +
        languages.hashCode;

  factory TemplateWordingsDtoOutputTemplatesInner.fromJson(Map<String, dynamic> json) => _$TemplateWordingsDtoOutputTemplatesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateWordingsDtoOutputTemplatesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

