//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'cost_settings_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostSettingsDto {
  /// Returns a new [CostSettingsDto] instance.
  CostSettingsDto({

    required  this.botBudget,

    required  this.whatsappBudget,

    required  this.usdRate,

    required  this.usdRateAuto,

    required  this.groqPaidPlan,
  });

          // minimum: 0
          // maximum: 1000000
  @JsonKey(
    
    name: r'botBudget',
    required: true,
    includeIfNull: false,
  )


  final int botBudget;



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
    bool operator ==(Object other) => identical(this, other) || other is CostSettingsDto &&
      other.botBudget == botBudget &&
      other.whatsappBudget == whatsappBudget &&
      other.usdRate == usdRate &&
      other.usdRateAuto == usdRateAuto &&
      other.groqPaidPlan == groqPaidPlan;

    @override
    int get hashCode =>
        botBudget.hashCode +
        whatsappBudget.hashCode +
        usdRate.hashCode +
        usdRateAuto.hashCode +
        groqPaidPlan.hashCode;

  factory CostSettingsDto.fromJson(Map<String, dynamic> json) => _$CostSettingsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CostSettingsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

