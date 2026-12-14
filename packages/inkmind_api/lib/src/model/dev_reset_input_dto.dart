//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'dev_reset_input_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DevResetInputDto {
  /// Returns a new [DevResetInputDto] instance.
  DevResetInputDto({

    required  this.scope,
  });

  @JsonKey(
    
    name: r'scope',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DevResetInputDtoScopeEnum.unknownDefaultOpenApi,
  )


  final DevResetInputDtoScopeEnum scope;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DevResetInputDto &&
      other.scope == scope;

    @override
    int get hashCode =>
        scope.hashCode;

  factory DevResetInputDto.fromJson(Map<String, dynamic> json) => _$DevResetInputDtoFromJson(json);

  Map<String, dynamic> toJson() => _$DevResetInputDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DevResetInputDtoScopeEnum {
@JsonValue(r'conversations')
conversations(r'conversations'),
@JsonValue(r'customers')
customers(r'customers'),
@JsonValue(r'appointments')
appointments(r'appointments'),
@JsonValue(r'projects')
projects(r'projects'),
@JsonValue(r'payments')
payments(r'payments'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const DevResetInputDtoScopeEnum(this.value);

final String value;

@override
String toString() => value;
}


