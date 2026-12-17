//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output_providers_inner_daily_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutputProvidersInnerDailyInner {
  /// Returns a new [CostsMonthDtoOutputProvidersInnerDailyInner] instance.
  CostsMonthDtoOutputProvidersInnerDailyInner({

    required  this.day,

    required  this.amount,

    required  this.volume,
  });

          // minimum: 1
          // maximum: 31
  @JsonKey(
    
    name: r'day',
    required: true,
    includeIfNull: false,
  )


  final int day;



  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final num amount;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'volume',
    required: true,
    includeIfNull: false,
  )


  final int volume;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutputProvidersInnerDailyInner &&
      other.day == day &&
      other.amount == amount &&
      other.volume == volume;

    @override
    int get hashCode =>
        day.hashCode +
        amount.hashCode +
        volume.hashCode;

  factory CostsMonthDtoOutputProvidersInnerDailyInner.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputProvidersInnerDailyInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputProvidersInnerDailyInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

