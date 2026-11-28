//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'start_with_template_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StartWithTemplateDto {
  /// Returns a new [StartWithTemplateDto] instance.
  StartWithTemplateDto({

    required  this.templateName,

     this.languageCode,

     this.parameters,

     this.renderedBody,

     this.customerId,

     this.phone,

     this.customerName,

     this.initialStatus,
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



  @JsonKey(
    
    name: r'customerId',
    required: false,
    includeIfNull: false,
  )


  final String? customerId;



  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



  @JsonKey(
    
    name: r'customerName',
    required: false,
    includeIfNull: false,
  )


  final String? customerName;



  @JsonKey(
    
    name: r'initialStatus',
    required: false,
    includeIfNull: false,
  unknownEnumValue: StartWithTemplateDtoInitialStatusEnum.unknownDefaultOpenApi,
  )


  final StartWithTemplateDtoInitialStatusEnum? initialStatus;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StartWithTemplateDto &&
      other.templateName == templateName &&
      other.languageCode == languageCode &&
      other.parameters == parameters &&
      other.renderedBody == renderedBody &&
      other.customerId == customerId &&
      other.phone == phone &&
      other.customerName == customerName &&
      other.initialStatus == initialStatus;

    @override
    int get hashCode =>
        templateName.hashCode +
        languageCode.hashCode +
        parameters.hashCode +
        renderedBody.hashCode +
        customerId.hashCode +
        phone.hashCode +
        customerName.hashCode +
        initialStatus.hashCode;

  factory StartWithTemplateDto.fromJson(Map<String, dynamic> json) => _$StartWithTemplateDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StartWithTemplateDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum StartWithTemplateDtoInitialStatusEnum {
@JsonValue(r'bot_active')
botActive(r'bot_active'),
@JsonValue(r'staff_handling')
staffHandling(r'staff_handling'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const StartWithTemplateDtoInitialStatusEnum(this.value);

final String value;

@override
String toString() => value;
}


