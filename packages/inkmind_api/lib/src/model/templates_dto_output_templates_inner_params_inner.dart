//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'templates_dto_output_templates_inner_params_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplatesDtoOutputTemplatesInnerParamsInner {
  /// Returns a new [TemplatesDtoOutputTemplatesInnerParamsInner] instance.
  TemplatesDtoOutputTemplatesInnerParamsInner({

    required  this.index,

    required  this.label,

    required  this.placeholder,

     this.example,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'index',
    required: true,
    includeIfNull: false,
  )


  final int index;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



  @JsonKey(
    
    name: r'placeholder',
    required: true,
    includeIfNull: false,
  )


  final String placeholder;



  @JsonKey(
    
    name: r'example',
    required: false,
    includeIfNull: false,
  )


  final String? example;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplatesDtoOutputTemplatesInnerParamsInner &&
      other.index == index &&
      other.label == label &&
      other.placeholder == placeholder &&
      other.example == example;

    @override
    int get hashCode =>
        index.hashCode +
        label.hashCode +
        placeholder.hashCode +
        example.hashCode;

  factory TemplatesDtoOutputTemplatesInnerParamsInner.fromJson(Map<String, dynamic> json) => _$TemplatesDtoOutputTemplatesInnerParamsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$TemplatesDtoOutputTemplatesInnerParamsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

