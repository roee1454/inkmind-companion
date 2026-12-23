//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner_variables_inner_example.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_wordings_dto_output_templates_inner_variables_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateWordingsDtoOutputTemplatesInnerVariablesInner {
  /// Returns a new [TemplateWordingsDtoOutputTemplatesInnerVariablesInner] instance.
  TemplateWordingsDtoOutputTemplatesInnerVariablesInner({

    required  this.key,

    required  this.label,

    required  this.example,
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
    
    name: r'example',
    required: true,
    includeIfNull: false,
  )


  final TemplateWordingsDtoOutputTemplatesInnerVariablesInnerExample example;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateWordingsDtoOutputTemplatesInnerVariablesInner &&
      other.key == key &&
      other.label == label &&
      other.example == example;

    @override
    int get hashCode =>
        key.hashCode +
        label.hashCode +
        example.hashCode;

  factory TemplateWordingsDtoOutputTemplatesInnerVariablesInner.fromJson(Map<String, dynamic> json) => _$TemplateWordingsDtoOutputTemplatesInnerVariablesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateWordingsDtoOutputTemplatesInnerVariablesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

