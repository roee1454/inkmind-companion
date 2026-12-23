//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/template_wordings_dto_output_templates_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'template_wordings_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateWordingsDtoOutput {
  /// Returns a new [TemplateWordingsDtoOutput] instance.
  TemplateWordingsDtoOutput({

    required  this.canSubmit,

    required  this.templates,
  });

  @JsonKey(
    
    name: r'canSubmit',
    required: true,
    includeIfNull: false,
  )


  final bool canSubmit;



  @JsonKey(
    
    name: r'templates',
    required: true,
    includeIfNull: false,
  )


  final List<TemplateWordingsDtoOutputTemplatesInner> templates;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateWordingsDtoOutput &&
      other.canSubmit == canSubmit &&
      other.templates == templates;

    @override
    int get hashCode =>
        canSubmit.hashCode +
        templates.hashCode;

  factory TemplateWordingsDtoOutput.fromJson(Map<String, dynamic> json) => _$TemplateWordingsDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateWordingsDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

