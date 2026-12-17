//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'templates_dto_output_catalog_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplatesDtoOutputCatalogInner {
  /// Returns a new [TemplatesDtoOutputCatalogInner] instance.
  TemplatesDtoOutputCatalogInner({

    required  this.name,

    required  this.displayName,

    required  this.description,

    required  this.step,

    required  this.approvedLanguages,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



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



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'step',
    required: true,
    includeIfNull: true,
  )


  final int? step;



  @JsonKey(
    
    name: r'approvedLanguages',
    required: true,
    includeIfNull: false,
  )


  final List<String> approvedLanguages;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplatesDtoOutputCatalogInner &&
      other.name == name &&
      other.displayName == displayName &&
      other.description == description &&
      other.step == step &&
      other.approvedLanguages == approvedLanguages;

    @override
    int get hashCode =>
        name.hashCode +
        displayName.hashCode +
        description.hashCode +
        (step == null ? 0 : step.hashCode) +
        approvedLanguages.hashCode;

  factory TemplatesDtoOutputCatalogInner.fromJson(Map<String, dynamic> json) => _$TemplatesDtoOutputCatalogInnerFromJson(json);

  Map<String, dynamic> toJson() => _$TemplatesDtoOutputCatalogInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

