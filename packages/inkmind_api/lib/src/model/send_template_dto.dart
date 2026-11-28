//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'send_template_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendTemplateDto {
  /// Returns a new [SendTemplateDto] instance.
  SendTemplateDto({

    required  this.templateName,

     this.languageCode,

     this.parameters,

     this.renderedBody,
  });

  @JsonKey(
    
    name: r'templateName',
    required: true,
    includeIfNull: false,
  )


  final String templateName;



  @JsonKey(
    
    name: r'languageCode',
    required: false,
    includeIfNull: false,
  )


  final String? languageCode;



  @JsonKey(
    
    name: r'parameters',
    required: false,
    includeIfNull: false,
  )


  final List<String>? parameters;



  @JsonKey(
    
    name: r'renderedBody',
    required: false,
    includeIfNull: false,
  )


  final String? renderedBody;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendTemplateDto &&
      other.templateName == templateName &&
      other.languageCode == languageCode &&
      other.parameters == parameters &&
      other.renderedBody == renderedBody;

    @override
    int get hashCode =>
        templateName.hashCode +
        languageCode.hashCode +
        parameters.hashCode +
        renderedBody.hashCode;

  factory SendTemplateDto.fromJson(Map<String, dynamic> json) => _$SendTemplateDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SendTemplateDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

