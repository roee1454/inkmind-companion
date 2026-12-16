//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of10.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOf10 {
  /// Returns a new [BotCardDecisionDtoDecisionOneOf10] instance.
  BotCardDecisionDtoDecisionOneOf10({

    required  this.action,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOf10ActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOf10ActionEnum action;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOf10 &&
      other.action == action;

    @override
    int get hashCode =>
        action.hashCode;

  factory BotCardDecisionDtoDecisionOneOf10.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOf10FromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOf10ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionOneOf10ActionEnum {
@JsonValue(r'forfeit')
forfeit(r'forfeit'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOf10ActionEnum(this.value);

final String value;

@override
String toString() => value;
}


