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

    required  this.claudeBudget,

    required  this.whatsappBudget,

    required  this.usdRate,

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
    
    name: r'groqPaidPlan',
    required: true,
    includeIfNull: false,
  )


  final bool groqPaidPlan;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostSettingsDto &&
      other.claudeBudget == claudeBudget &&
      other.whatsappBudget == whatsappBudget &&
      other.usdRate == usdRate &&
      other.groqPaidPlan == groqPaidPlan;

    @override
    int get hashCode =>
        claudeBudget.hashCode +
        whatsappBudget.hashCode +
        usdRate.hashCode +
        groqPaidPlan.hashCode;

  factory CostSettingsDto.fromJson(Map<String, dynamic> json) => _$CostSettingsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CostSettingsDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

