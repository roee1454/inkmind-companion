//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of4.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOf4 {
  /// Returns a new [BotCardDecisionDtoDecisionOneOf4] instance.
  BotCardDecisionDtoDecisionOneOf4({

    required  this.action,

    required  this.start,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOf4ActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOf4ActionEnum action;



  @JsonKey(
    
    name: r'start',
    required: true,
    includeIfNull: false,
  )


  final DateTime start;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOf4 &&
      other.action == action &&
      other.start == start;

    @override
    int get hashCode =>
        action.hashCode +
        start.hashCode;

  factory BotCardDecisionDtoDecisionOneOf4.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOf4FromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOf4ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionOneOf4ActionEnum {
@JsonValue(r'propose_slot')
proposeSlot(r'propose_slot'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOf4ActionEnum(this.value);

final String value;

@override
String toString() => value;
}


