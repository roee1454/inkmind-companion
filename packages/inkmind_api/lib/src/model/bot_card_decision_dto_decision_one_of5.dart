//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision_one_of5.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecisionOneOf5 {
  /// Returns a new [BotCardDecisionDtoDecisionOneOf5] instance.
  BotCardDecisionDtoDecisionOneOf5({

    required  this.action,

    required  this.reason,

     this.text,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOf5ActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOf5ActionEnum action;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionOneOf5ReasonEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionOneOf5ReasonEnum reason;



  @JsonKey(
    
    name: r'text',
    required: false,
    includeIfNull: false,
  )


  final String? text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecisionOneOf5 &&
      other.action == action &&
      other.reason == reason &&
      other.text == text;

    @override
    int get hashCode =>
        action.hashCode +
        reason.hashCode +
        text.hashCode;

  factory BotCardDecisionDtoDecisionOneOf5.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionOneOf5FromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionOneOf5ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionOneOf5ActionEnum {
@JsonValue(r'reject')
reject(r'reject'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOf5ActionEnum(this.value);

final String value;

@override
String toString() => value;
}



enum BotCardDecisionDtoDecisionOneOf5ReasonEnum {
@JsonValue(r'artist_unavailable')
artistUnavailable(r'artist_unavailable'),
@JsonValue(r'slot_reserved')
slotReserved(r'slot_reserved'),
@JsonValue(r'needs_more_time')
needsMoreTime(r'needs_more_time'),
@JsonValue(r'other')
other(r'other'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionOneOf5ReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


