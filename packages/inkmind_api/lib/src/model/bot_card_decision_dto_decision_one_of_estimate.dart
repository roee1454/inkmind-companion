//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of_estimate.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOfEstimate {
  /// Returns a new [BotCardDecisionDtoDecisionOneOfEstimate] instance.
  BotCardDecisionDtoDecisionOneOfEstimate({

    required  this.priceMin,

    required  this.priceMax,

    required  this.durationMinutes,

     this.sessions,

    required  this.deposit,
  });

          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMin',
    required: true,
    includeIfNull: false,
  )


  final int priceMin;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'priceMax',
    required: true,
    includeIfNull: false,
  )


  final int priceMax;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'durationMinutes',
    required: true,
    includeIfNull: false,
  )


  final int durationMinutes;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'sessions',
    required: false,
    includeIfNull: false,
  )


  final int? sessions;



          // minimum: 0
          // maximum: 9007199254740991
  @JsonKey(
    
    name: r'deposit',
    required: true,
    includeIfNull: false,
  )


  final int deposit;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOfEstimate &&
      other.priceMin == priceMin &&
      other.priceMax == priceMax &&
      other.durationMinutes == durationMinutes &&
      other.sessions == sessions &&
      other.deposit == deposit;

    @override
    int get hashCode =>
        priceMin.hashCode +
        priceMax.hashCode +
        durationMinutes.hashCode +
        sessions.hashCode +
        deposit.hashCode;

  factory BotCardDecisionDtoDecisionOneOfEstimate.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOfEstimateFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOfEstimateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

