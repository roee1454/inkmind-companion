//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/templates_dto_output_catalog_inner.dart';
import 'package:inkmind_api/src/model/templates_dto_output_templates_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'templates_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplatesDtoOutput {
  /// Returns a new [TemplatesDtoOutput] instance.
  TemplatesDtoOutput({

    required  this.templates,

    required  this.hasApprovedTemplates,

    required  this.catalog,
  });

  @JsonKey(
    
    name: r'templates',
    required: true,
    includeIfNull: false,
  )


  final List<TemplatesDtoOutputTemplatesInner> templates;



  @JsonKey(
    
    name: r'hasApprovedTemplates',
    required: true,
    includeIfNull: false,
  )


  final bool hasApprovedTemplates;



  @JsonKey(
    
    name: r'catalog',
    required: true,
    includeIfNull: false,
  )


  final List<TemplatesDtoOutputCatalogInner> catalog;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplatesDtoOutput &&
      other.templates == templates &&
      other.hasApprovedTemplates == hasApprovedTemplates &&
      other.catalog == catalog;

    @override
    int get hashCode =>
        templates.hashCode +
        hasApprovedTemplates.hashCode +
        catalog.hashCode;

  factory TemplatesDtoOutput.fromJson(Map<String, dynamic> json) => _$TemplatesDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TemplatesDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

