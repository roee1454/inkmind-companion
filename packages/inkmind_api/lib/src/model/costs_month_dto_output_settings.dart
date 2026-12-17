//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output_settings.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutputSettings {
  /// Returns a new [CostsMonthDtoOutputSettings] instance.
  CostsMonthDtoOutputSettings({

    required  this.claudeBudget,

    required  this.whatsappBudget,

    required  this.usdRate,

    required  this.usdRateAuto,

    required  this.groqPaidPlan,
  });

          // minimum: 0
          // maximum: 1000000
  @JsonKey(
    
    name: r'claudeBudget',
    required: true,
    includeIfNull: false,
  )


  final int claudeBudget;



          // minimum: 0
          // maximum: 1000000
  @JsonKey(
    
    name: r'whatsappBudget',
    required: true,
    includeIfNull: false,
  )


  final int whatsappBudget;



          // minimum: 0
          // maximum: 10000
  @JsonKey(
    
    name: r'usdRate',
    required: true,
    includeIfNull: false,
  )


  final num usdRate;



  @JsonKey(
    
    name: r'usdRateAuto',
    required: true,
    includeIfNull: false,
  )


  final bool usdRateAuto;



  @JsonKey(
    
    name: r'groqPaidPlan',
    required: true,
    includeIfNull: false,
  )


  final bool groqPaidPlan;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutputSettings &&
      other.claudeBudget == claudeBudget &&
      other.whatsappBudget == whatsappBudget &&
      other.usdRate == usdRate &&
      other.usdRateAuto == usdRateAuto &&
      other.groqPaidPlan == groqPaidPlan;

    @override
    int get hashCode =>
        claudeBudget.hashCode +
        whatsappBudget.hashCode +
        usdRate.hashCode +
        usdRateAuto.hashCode +
        groqPaidPlan.hashCode;

  factory CostsMonthDtoOutputSettings.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

