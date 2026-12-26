//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of13.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOf13 {
  /// Returns a new [BotCardDecisionDtoDecisionOneOf13] instance.
  BotCardDecisionDtoDecisionOneOf13({

    required  this.action,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOf13ActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOf13ActionEnum action;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOf13 &&
      other.action == action;

    @override
    int get hashCode =>
        action.hashCode;

  factory BotCardDecisionDtoDecisionOneOf13.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOf13FromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOf13ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionOneOf13ActionEnum {
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOf13ActionEnum(this.value);

final String value;

@override
String toString() => value;
}


