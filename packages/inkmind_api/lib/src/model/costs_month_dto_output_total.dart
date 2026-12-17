//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output_total.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutputTotal {
  /// Returns a new [CostsMonthDtoOutputTotal] instance.
  CostsMonthDtoOutputTotal({

    required  this.amount,

    required  this.budget,

    required  this.forecast,

    required  this.budgetState,

    required  this.previousToDate,
  });

          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final int amount;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'budget',
    required: true,
    includeIfNull: true,
  )


  final int? budget;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'forecast',
    required: true,
    includeIfNull: false,
  )


  final int forecast;



  @JsonKey(
    
    name: r'budgetState',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CostsMonthDtoOutputTotalBudgetStateEnum.unknownDefaultOpenApi,
  )


  final CostsMonthDtoOutputTotalBudgetStateEnum budgetState;



          // minimum: -9007199254740991
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'previousToDate',
    required: true,
    includeIfNull: true,
  )


  final int? previousToDate;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutputTotal &&
      other.amount == amount &&
      other.budget == budget &&
      other.forecast == forecast &&
      other.budgetState == budgetState &&
      other.previousToDate == previousToDate;

    @override
    int get hashCode =>
        amount.hashCode +
        (budget == null ? 0 : budget.hashCode) +
        forecast.hashCode +
        budgetState.hashCode +
        (previousToDate == null ? 0 : previousToDate.hashCode);

  factory CostsMonthDtoOutputTotal.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputTotalFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputTotalToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CostsMonthDtoOutputTotalBudgetStateEnum {
@JsonValue(r'none')
none(r'none'),
@JsonValue(r'ok')
ok(r'ok'),
@JsonValue(r'warn')
warn(r'warn'),
@JsonValue(r'over')
over(r'over'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CostsMonthDtoOutputTotalBudgetStateEnum(this.value);

final String value;

@override
String toString() => value;
}


