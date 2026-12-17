//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output_exchange_rate.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutputExchangeRate {
  /// Returns a new [CostsMonthDtoOutputExchangeRate] instance.
  CostsMonthDtoOutputExchangeRate({

    required  this.value,

    required  this.source_,

    required  this.date,
  });

          // minimum: 0
  @JsonKey(
    
    name: r'value',
    required: true,
    includeIfNull: false,
  )


  final num value;



  @JsonKey(
    
    name: r'source',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CostsMonthDtoOutputExchangeRateSource_Enum.unknownDefaultOpenApi,
  )


  final CostsMonthDtoOutputExchangeRateSource_Enum source_;



  @JsonKey(
    
    name: r'date',
    required: true,
    includeIfNull: true,
  )


  final DateTime? date;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutputExchangeRate &&
      other.value == value &&
      other.source_ == source_ &&
      other.date == date;

    @override
    int get hashCode =>
        value.hashCode +
        source_.hashCode +
        (date == null ? 0 : date.hashCode);

  factory CostsMonthDtoOutputExchangeRate.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputExchangeRateFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputExchangeRateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CostsMonthDtoOutputExchangeRateSource_Enum {
@JsonValue(r'boi')
boi(r'boi'),
@JsonValue(r'ecb')
ecb(r'ecb'),
@JsonValue(r'manual')
manual(r'manual'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CostsMonthDtoOutputExchangeRateSource_Enum(this.value);

final String value;

@override
String toString() => value;
}


