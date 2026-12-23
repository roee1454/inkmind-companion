//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/templates_dto_output_templates_inner_params_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'templates_dto_output_templates_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplatesDtoOutputTemplatesInner {
  /// Returns a new [TemplatesDtoOutputTemplatesInner] instance.
  TemplatesDtoOutputTemplatesInner({

    required  this.id,

    required  this.name,

    required  this.key,

    required  this.custom,

    required  this.displayName,

    required  this.description,

    required  this.language,

    required  this.category,

    required  this.status,

    required  this.step,

    required  this.bodyText,

    required  this.params,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'custom',
    required: true,
    includeIfNull: false,
  )


  final bool custom;



  @JsonKey(
    
    name: r'displayName',
    required: true,
    includeIfNull: false,
  )


  final String displayName;



  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: false,
  )


  final String description;



  @JsonKey(
    
    name: r'language',
    required: true,
    includeIfNull: false,
  )


  final String language;



  @JsonKey(
    
    name: r'category',
    required: true,
    includeIfNull: false,
  )


  final String category;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  )


  final String status;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'step',
    required: true,
    includeIfNull: true,
  )


  final int? step;



  @JsonKey(
    
    name: r'bodyText',
    required: true,
    includeIfNull: false,
  )


  final String bodyText;



  @JsonKey(
    
    name: r'params',
    required: true,
    includeIfNull: false,
  )


  final List<TemplatesDtoOutputTemplatesInnerParamsInner> params;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplatesDtoOutputTemplatesInner &&
      other.id == id &&
      other.name == name &&
      other.key == key &&
      other.custom == custom &&
      other.displayName == displayName &&
      other.description == description &&
      other.language == language &&
      other.category == category &&
      other.status == status &&
      other.step == step &&
      other.bodyText == bodyText &&
      other.params == params;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        key.hashCode +
        custom.hashCode +
        displayName.hashCode +
        description.hashCode +
        language.hashCode +
        category.hashCode +
        status.hashCode +
        (step == null ? 0 : step.hashCode) +
        bodyText.hashCode +
        params.hashCode;

  factory TemplatesDtoOutputTemplatesInner.fromJson(Map<String, dynamic> json) => _$TemplatesDtoOutputTemplatesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$TemplatesDtoOutputTemplatesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

