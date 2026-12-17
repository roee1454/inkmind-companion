//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output_providers_inner_allowances_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutputProvidersInnerAllowancesInner {
  /// Returns a new [CostsMonthDtoOutputProvidersInnerAllowancesInner] instance.
  CostsMonthDtoOutputProvidersInnerAllowancesInner({

    required  this.key,

    required  this.label,

    required  this.used,

    required  this.limit,

    required  this.unit,

    required  this.state,

    required  this.resetsAt,
  });

  @JsonKey(
    
    name: r'key',
    required: true,
    includeIfNull: false,
  )


  final String key;



  @JsonKey(
    
    name: r'label',
    required: true,
    includeIfNull: false,
  )


  final String label;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'used',
    required: true,
    includeIfNull: false,
  )


  final int used;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'limit',
    required: true,
    includeIfNull: false,
  )


  final int limit;



  @JsonKey(
    
    name: r'unit',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum.unknownDefaultOpenApi,
  )


  final CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum unit;



  @JsonKey(
    
    name: r'state',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum.unknownDefaultOpenApi,
  )


  final CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum state;



  @JsonKey(
    
    name: r'resetsAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? resetsAt;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutputProvidersInnerAllowancesInner &&
      other.key == key &&
      other.label == label &&
      other.used == used &&
      other.limit == limit &&
      other.unit == unit &&
      other.state == state &&
      other.resetsAt == resetsAt;

    @override
    int get hashCode =>
        key.hashCode +
        label.hashCode +
        used.hashCode +
        limit.hashCode +
        unit.hashCode +
        state.hashCode +
        (resetsAt == null ? 0 : resetsAt.hashCode);

  factory CostsMonthDtoOutputProvidersInnerAllowancesInner.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputProvidersInnerAllowancesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputProvidersInnerAllowancesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum {
@JsonValue(r'messages')
messages(r'messages'),
@JsonValue(r'seconds')
seconds(r'seconds'),
@JsonValue(r'requests')
requests(r'requests'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CostsMonthDtoOutputProvidersInnerAllowancesInnerUnitEnum(this.value);

final String value;

@override
String toString() => value;
}



enum CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum {
@JsonValue(r'ok')
ok(r'ok'),
@JsonValue(r'warn')
warn(r'warn'),
@JsonValue(r'over')
over(r'over'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CostsMonthDtoOutputProvidersInnerAllowancesInnerStateEnum(this.value);

final String value;

@override
String toString() => value;
}


