//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of6.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOf6 {
  /// Returns a new [BotCardDecisionDtoDecisionOneOf6] instance.
  BotCardDecisionDtoDecisionOneOf6({

    required  this.action,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOf6ActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOf6ActionEnum action;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOf6 &&
      other.action == action;

    @override
    int get hashCode =>
        action.hashCode;

  factory BotCardDecisionDtoDecisionOneOf6.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOf6FromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOf6ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionOneOf6ActionEnum {
@JsonValue(r'verify')
verify(r'verify'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOf6ActionEnum(this.value);

final String value;

@override
String toString() => value;
}


