//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:inkmind_api/src/model/bot_card_decision_dto_decision.dart';
import 'package:json_annotation/json_annotation.dart';

part 'bot_card_decision_dto.g.dart';


@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BotCardDecisionDto {
  /// Returns a new [BotCardDecisionDto] instance.
  BotCardDecisionDto({

    required  this.decision,
  });

  @JsonKey(
    
    name: r'decision',
    required: true,
    includeIfNull: false,
  )


  final BotCardDecisionDtoDecision decision;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BotCardDecisionDto &&
      other.decision == decision;

    @override
    int get hashCode =>
        decision.hashCode;

  factory BotCardDecisionDto.fromJson(Map<String, dynamic> json) => _$BotCardDecisionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BotCardDecisionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

