//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of5.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of8.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of1.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of9.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of11.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of6.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of_estimate.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of3.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of13.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of4.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of12.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of7.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of10.dart';
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision_one_of2.dart';
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto_decision.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDtoDecision {
  /// Returns a new [BotCardDecisionDtoDecision] instance.
  BotCardDecisionDtoDecision({

    required  this.action,

    required  this.estimate,

    required  this.start,

    required  this.reason,

     this.text,
  });

  @JsonKey(
    
    name: r'action',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionActionEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionActionEnum action;



  @JsonKey(
    
    name: r'estimate',
    required: true,
    includeIfNull: false,
  )


  final BotCardDecisionDtoDecisionOneOfEstimate estimate;



  @JsonKey(
    
    name: r'start',
    required: true,
    includeIfNull: false,
  )


  final DateTime start;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BotCardDecisionDtoDecisionReasonEnum.unknownDefaultOpenApi,
  )


  final BotCardDecisionDtoDecisionReasonEnum reason;



  @JsonKey(
    
    name: r'text',
    required: false,
    includeIfNull: false,
  )


  final String? text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDtoDecision &&
      other.action == action &&
      other.estimate == estimate &&
      other.start == start &&
      other.reason == reason &&
      other.text == text;

    @override
    int get hashCode =>
        action.hashCode +
        estimate.hashCode +
        start.hashCode +
        reason.hashCode +
        text.hashCode;

  factory BotCardDecisionDtoDecision.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoDecisionFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoDecisionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


enum BotCardDecisionDtoDecisionActionEnum {
@JsonValue(r'no_show')
noShow(r'no_show'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const BotCardDecisionDtoDecisionActionEnum(this.value);

final String value;

@override
String toString() => value;
}



enum BotCardDecisionDtoDecisionReasonEnum {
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

const BotCardDecisionDtoDecisionReasonEnum(this.value);

final String value;

@override
String toString() => value;
}


