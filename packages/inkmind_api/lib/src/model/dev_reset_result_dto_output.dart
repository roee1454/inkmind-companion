//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'dev_reset_result_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DevResetResultDtoOutput {
  /// Returns a new [DevResetResultDtoOutput] instance.
  DevResetResultDtoOutput({

    required  this.scope,

    required  this.deleted,
  });

  @JsonKey(
    
    name: r'scope',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DevResetResultDtoOutputScopeEnum.unknownDefaultOpenApi,
  )


  final DevResetResultDtoOutputScopeEnum scope;



  @JsonKey(
    
    name: r'deleted',
    required: true,
    includeIfNull: false,
  )


  final Map<String, int> deleted;





    @override
    bool operator ==(Object other) => identical(this, other) || other is DevResetResultDtoOutput &&
      other.scope == scope &&
      other.deleted == deleted;

    @override
    int get hashCode =>
        scope.hashCode +
        deleted.hashCode;

  factory DevResetResultDtoOutput.fromJson(Map<String, dynamic> json) => _$DevResetResultDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$DevResetResultDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum DevResetResultDtoOutputScopeEnum {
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

const DevResetResultDtoOutputScopeEnum(this.value);

final String value;

@override
String toString() => value;
}


