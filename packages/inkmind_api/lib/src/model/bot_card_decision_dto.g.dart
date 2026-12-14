// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDto _$BotCardDecisionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BotCardDecisionDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['decision']);
      final val = BotCardDecisionDto(
        decision: $checkedConvert(
          'decision',
          (v) => BotCardDecisionDtoDecision.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BotCardDecisionDtoToJson(BotCardDecisionDto instance) =>
    <String, dynamic>{'decision': instance.decision.toJson()};
