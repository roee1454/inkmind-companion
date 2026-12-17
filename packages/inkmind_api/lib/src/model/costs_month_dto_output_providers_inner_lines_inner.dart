//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output_providers_inner_lines_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutputProvidersInnerLinesInner {
  /// Returns a new [CostsMonthDtoOutputProvidersInnerLinesInner] instance.
  CostsMonthDtoOutputProvidersInnerLinesInner({

    required  this.key,

    required  this.label,

    required  this.detail,

    required  this.amount,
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



  @JsonKey(
    
    name: r'detail',
    required: true,
    includeIfNull: true,
  )


  final String? detail;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: true,
  )


  final int? amount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutputProvidersInnerLinesInner &&
      other.key == key &&
      other.label == label &&
      other.detail == detail &&
      other.amount == amount;

    @override
    int get hashCode =>
        key.hashCode +
        label.hashCode +
        (detail == null ? 0 : detail.hashCode) +
        (amount == null ? 0 : amount.hashCode);

  factory CostsMonthDtoOutputProvidersInnerLinesInner.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputProvidersInnerLinesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputProvidersInnerLinesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

