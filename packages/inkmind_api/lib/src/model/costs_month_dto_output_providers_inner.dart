//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner_lines_inner.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner_error.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner_allowances_inner.dart';
import 'package:inkmind_api/src/model/costs_month_dto_output_providers_inner_daily_inner.dart';
import 'package:json_annotation/json_annotation.dart';

part 'costs_month_dto_output_providers_inner.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CostsMonthDtoOutputProvidersInner {
  /// Returns a new [CostsMonthDtoOutputProvidersInner] instance.
  CostsMonthDtoOutputProvidersInner({

    required  this.provider,

    required  this.status,

    required  this.estimated,

    required  this.syncedAt,

    required  this.error,

    required  this.amount,

    required  this.budget,

    required  this.forecast,

    required  this.budgetState,

    required  this.overSince,

    required  this.projectedOverOn,

    required  this.lines,

    required  this.allowances,

    required  this.daily,
  });

          /// `google`: what the customer bot's language models cost, most of it Google's Gemini.
  @JsonKey(
    
    name: r'provider',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CostsMonthDtoOutputProvidersInnerProviderEnum.unknownDefaultOpenApi,
  )


  final CostsMonthDtoOutputProvidersInnerProviderEnum provider;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CostsMonthDtoOutputProvidersInnerStatusEnum.unknownDefaultOpenApi,
  )


  final CostsMonthDtoOutputProvidersInnerStatusEnum status;



  @JsonKey(
    
    name: r'estimated',
    required: true,
    includeIfNull: false,
  )


  final bool estimated;



  @JsonKey(
    
    name: r'syncedAt',
    required: true,
    includeIfNull: true,
  )


  final DateTime? syncedAt;



  @JsonKey(
    
    name: r'error',
    required: true,
    includeIfNull: true,
  )


  final CostsMonthDtoOutputProvidersInnerError? error;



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
  unknownEnumValue: CostsMonthDtoOutputProvidersInnerBudgetStateEnum.unknownDefaultOpenApi,
  )


  final CostsMonthDtoOutputProvidersInnerBudgetStateEnum budgetState;



  @JsonKey(
    
    name: r'overSince',
    required: true,
    includeIfNull: true,
  )


  final DateTime? overSince;



  @JsonKey(
    
    name: r'projectedOverOn',
    required: true,
    includeIfNull: true,
  )


  final DateTime? projectedOverOn;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<CostsMonthDtoOutputProvidersInnerLinesInner> lines;



  @JsonKey(
    
    name: r'allowances',
    required: true,
    includeIfNull: false,
  )


  final List<CostsMonthDtoOutputProvidersInnerAllowancesInner> allowances;



  @JsonKey(
    
    name: r'daily',
    required: true,
    includeIfNull: false,
  )


  final List<CostsMonthDtoOutputProvidersInnerDailyInner> daily;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CostsMonthDtoOutputProvidersInner &&
      other.provider == provider &&
      other.status == status &&
      other.estimated == estimated &&
      other.syncedAt == syncedAt &&
      other.error == error &&
      other.amount == amount &&
      other.budget == budget &&
      other.forecast == forecast &&
      other.budgetState == budgetState &&
      other.overSince == overSince &&
      other.projectedOverOn == projectedOverOn &&
      other.lines == lines &&
      other.allowances == allowances &&
      other.daily == daily;

    @override
    int get hashCode =>
        provider.hashCode +
        status.hashCode +
        estimated.hashCode +
        (syncedAt == null ? 0 : syncedAt.hashCode) +
        (error == null ? 0 : error.hashCode) +
        amount.hashCode +
        (budget == null ? 0 : budget.hashCode) +
        forecast.hashCode +
        budgetState.hashCode +
        (overSince == null ? 0 : overSince.hashCode) +
        (projectedOverOn == null ? 0 : projectedOverOn.hashCode) +
        lines.hashCode +
        allowances.hashCode +
        daily.hashCode;

  factory CostsMonthDtoOutputProvidersInner.fromJson(Map<String, dynamic> json) => _$CostsMonthDtoOutputProvidersInnerFromJson(json);

  Map<String, dynamic> toJson() => _$CostsMonthDtoOutputProvidersInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum CostsMonthDtoOutputProvidersInnerProviderEnum {
@JsonValue(r'google')
google(r'google'),
@JsonValue(r'whatsapp')
whatsapp(r'whatsapp'),
@JsonValue(r'groq')
groq(r'groq'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CostsMonthDtoOutputProvidersInnerProviderEnum(this.value);

final String value;

@override
String toString() => value;
}



enum CostsMonthDtoOutputProvidersInnerStatusEnum {
@JsonValue(r'ok')
ok(r'ok'),
@JsonValue(r'not_configured')
notConfigured(r'not_configured'),
@JsonValue(r'pending')
pending(r'pending'),
@JsonValue(r'failed')
failed(r'failed'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CostsMonthDtoOutputProvidersInnerStatusEnum(this.value);

final String value;

@override
String toString() => value;
}



enum CostsMonthDtoOutputProvidersInnerBudgetStateEnum {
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

const CostsMonthDtoOutputProvidersInnerBudgetStateEnum(this.value);

final String value;

@override
String toString() => value;
}


