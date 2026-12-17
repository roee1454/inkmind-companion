//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output_providers_inner_error.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutputProvidersInnerError {
  /// Returns a new [CostsMonthDtoOutputProvidersInnerError] instance.
  CostsMonthDtoOutputProvidersInnerError({

    required  this.code,

    required  this.message,
  });

  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CostsMonthDtoOutputProvidersInnerErrorCodeEnum.unknownDefaultOpenApi,
  )


  final CostsMonthDtoOutputProvidersInnerErrorCodeEnum code;



  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final String message;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutputProvidersInnerError &&
      other.code == code &&
      other.message == message;

    @override
    int get hashCode =>
        code.hashCode +
        message.hashCode;

  factory CostsMonthDtoOutputProvidersInnerError.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputProvidersInnerErrorFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputProvidersInnerErrorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CostsMonthDtoOutputProvidersInnerErrorCodeEnum {
@JsonValue(r'unauthorized')
unauthorized(r'unauthorized'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'currency')
currency(r'currency'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CostsMonthDtoOutputProvidersInnerErrorCodeEnum(this.value);

final String value;

@override
String toString() => value;
}


