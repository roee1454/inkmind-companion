//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of8.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOf8 {
  /// Returns a new [BotCardDecisionDtoDecisionOneOf8] instance.
  BotCardDecisionDtoDecisionOneOf8({

    required  this.action,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOf8ActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOf8ActionEnum action;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOf8 &&
      other.action == action;

    @override
    int get hashCode =>
        action.hashCode;

  factory BotCardDecisionDtoDecisionOneOf8.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOf8FromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOf8ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionOneOf8ActionEnum {
@JsonValue(r'will_talk')
willTalk(r'will_talk'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOf8ActionEnum(this.value);

final String value;

@override
String toString() => value;
}


