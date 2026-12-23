//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'template_wording_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TemplateWordingDtoOutput {
  /// Returns a new [TemplateWordingDtoOutput] instance.
  TemplateWordingDtoOutput({

    required  this.id,

    required  this.templateKey,

    required  this.language,

    required  this.body,

    required  this.state,

    required  this.inUse,

    required  this.reason,

    required  this.submittedAt,

    required  this.decidedAt,

    required  this.submittedByName,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'templateKey',
    required: true,
    includeIfNull: false,
  )


  final String templateKey;



  @JsonKey(
    
    name: r'language',
    required: true,
    includeIfNull: false,
  unknownEnumValue: TemplateWordingDtoOutputLanguageEnum.unknownDefaultOpenApi,
  )


  final TemplateWordingDtoOutputLanguageEnum language;



  @JsonKey(
    
    name: r'body',
    required: true,
    includeIfNull: false,
  )


  final String body;



  @JsonKey(
    
    name: r'state',
    required: true,
    includeIfNull: false,
  unknownEnumValue: TemplateWordingDtoOutputStateEnum.unknownDefaultOpenApi,
  )


  final TemplateWordingDtoOutputStateEnum state;



  @JsonKey(
    
    name: r'inUse',
    required: true,
    includeIfNull: false,
  )


  final bool inUse;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: true,
  )


  final String? reason;



  @JsonKey(
    
    name: r'submittedAt',
    required: true,
    includeIfNull: false,
  )


  final DateTime submittedAt;



  @JsonKey(
    
    name: r'decidedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? decidedAt;



  @JsonKey(
    
    name: r'submittedByName',
    required: true,
    includeIfNull: true,
  )


  final String? submittedByName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TemplateWordingDtoOutput &&
      other.id == id &&
      other.templateKey == templateKey &&
      other.language == language &&
      other.body == body &&
      other.state == state &&
      other.inUse == inUse &&
      other.reason == reason &&
      other.submittedAt == submittedAt &&
      other.decidedAt == decidedAt &&
      other.submittedByName == submittedByName;

    @override
    int get hashCode =>
        id.hashCode +
        templateKey.hashCode +
        language.hashCode +
        body.hashCode +
        state.hashCode +
        inUse.hashCode +
        (reason == null ? 0 : reason.hashCode) +
        submittedAt.hashCode +
        (decidedAt == null ? 0 : decidedAt.hashCode) +
        (submittedByName == null ? 0 : submittedByName.hashCode);

  factory TemplateWordingDtoOutput.fromJson(Map<String, dynamic> json) => _$TemplateWordingDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$TemplateWordingDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum TemplateWordingDtoOutputLanguageEnum {
@JsonValue(r'he')
he(r'he'),
@JsonValue(r'en')
en(r'en'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const TemplateWordingDtoOutputLanguageEnum(this.value);

final String value;

@override
String toString() => value;
}



enum TemplateWordingDtoOutputStateEnum {
@JsonValue(r'waiting')
waiting(r'waiting'),
@JsonValue(r'approved')
approved(r'approved'),
@JsonValue(r'marketing')
marketing(r'marketing'),
@JsonValue(r'rejected')
rejected(r'rejected'),
@JsonValue(r'stopped')
stopped(r'stopped'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const TemplateWordingDtoOutputStateEnum(this.value);

final String value;

@override
String toString() => value;
}


