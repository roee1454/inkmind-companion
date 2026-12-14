//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of2.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOf2 {
  /// Returns a new [BotCardDecisionDtoDecisionOneOf2] instance.
  BotCardDecisionDtoDecisionOneOf2({

    required  this.action,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOf2ActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOf2ActionEnum action;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOf2 &&
      other.action == action;

    @override
    int get hashCode =>
        action.hashCode;

  factory BotCardDecisionDtoDecisionOneOf2.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOf2FromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOf2ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionOneOf2ActionEnum {
@JsonValue(r'decline')
decline(r'decline'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOf2ActionEnum(this.value);

final String value;

@override
String toString() => value;
}


