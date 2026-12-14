//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of_estimate.dart';
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOf {
  /// Returns a new [BotCardDecisionDtoDecisionOneOf] instance.
  BotCardDecisionDtoDecisionOneOf({

    required  this.action,

    required  this.estimate,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOfActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOfActionEnum action;



  @JsonKey(
    
    name: r'estimate',
    required: true,
    includeIfNull: false,
  )


  final BotCardDecisionDtoDecisionOneOfEstimate estimate;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOf &&
      other.action == action &&
      other.estimate == estimate;

    @override
    int get hashCode =>
        action.hashCode +
        estimate.hashCode;

  factory BotCardDecisionDtoDecisionOneOf.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOfFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOfToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionOneOfActionEnum {
@JsonValue(r'estimate')
estimate(r'estimate'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOfActionEnum(this.value);

final String value;

@override
String toString() => value;
}


