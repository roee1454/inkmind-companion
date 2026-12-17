//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/costs_month_dto_output_exchange_rate.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_settings.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_total.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutput {
  /// Returns a new [CostsMonthDtoOutput] instance.
  CostsMonthDtoOutput({

    required  this.month,

    required  this.currency,

    required  this.daysInMonth,

    required  this.today,

    required  this.elapsedDays,

    required  this.total,

    required  this.providers,

    required  this.exchangeRate,

    required  this.settings,
  });

  @JsonKey(
    
    name: r'month',
    required: true,
    includeIfNull: false,
  )


  final String month;



  @JsonKey(
    
    name: r'currency',
    required: true,
    includeIfNull: false,
  )


  final String currency;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'daysInMonth',
    required: true,
    includeIfNull: false,
  )


  final int daysInMonth;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'today',
    required: true,
    includeIfNull: true,
  )


  final int? today;



  @JsonKey(
    
    name: r'elapsedDays',
    required: true,
    includeIfNull: false,
  )


  final num elapsedDays;



  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final CostsMonthDtoOutputTotal total;



  @JsonKey(
    
    name: r'providers',
    required: true,
    includeIfNull: false,
  )


  final List<CostsMonthDtoOutputProvidersInner> providers;



  @JsonKey(
    
    name: r'exchangeRate',
    required: true,
    includeIfNull: true,
  )


  final CostsMonthDtoOutputExchangeRate? exchangeRate;



  @JsonKey(
    
    name: r'settings',
    required: true,
    includeIfNull: false,
  )


  final CostsMonthDtoOutputSettings settings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutput &&
      other.month == month &&
      other.currency == currency &&
      other.daysInMonth == daysInMonth &&
      other.today == today &&
      other.elapsedDays == elapsedDays &&
      other.total == total &&
      other.providers == providers &&
      other.exchangeRate == exchangeRate &&
      other.settings == settings;

    @override
    int get hashCode =>
        month.hashCode +
        currency.hashCode +
        daysInMonth.hashCode +
        (today == null ? 0 : today.hashCode) +
        elapsedDays.hashCode +
        total.hashCode +
        providers.hashCode +
        (exchangeRate == null ? 0 : exchangeRate.hashCode) +
        settings.hashCode;

  factory CostsMonthDtoOutput.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

