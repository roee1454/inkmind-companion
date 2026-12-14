// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecision _$BotCardDecisionDtoDecisionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecision', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['action', 'estimate', 'start', 'reason'],
  );
  final val = BotCardDecisionDtoDecision(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionActionEnum.unknownDefaultOpenApi,
      ),
    ),
    estimate: $checkedConvert(
      'estimate',
      (v) => BotCardDecisionDtoDecisionOneOfEstimate.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
    start: $checkedConvert('start', (v) => DateTime.parse(v as String)),
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionReasonEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionReasonEnum.unknownDefaultOpenApi,
      ),
    ),
    text: $checkedConvert('text', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionToJson(
  BotCardDecisionDtoDecision instance,
) => <String, dynamic>{
  'action': _$BotCardDecisionDtoDecisionActionEnumEnumMap[instance.action]!,
  'estimate': instance.estimate.toJson(),
  'start': instance.start.toIso8601String(),
  'reason': _$BotCardDecisionDtoDecisionReasonEnumEnumMap[instance.reason]!,
  'text': ?instance.text,
};

const _$BotCardDecisionDtoDecisionActionEnumEnumMap = {
  BotCardDecisionDtoDecisionActionEnum.willTalk: 'will_talk',
  BotCardDecisionDtoDecisionActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$BotCardDecisionDtoDecisionReasonEnumEnumMap = {
  BotCardDecisionDtoDecisionReasonEnum.artistUnavailable: 'artist_unavailable',
  BotCardDecisionDtoDecisionReasonEnum.slotReserved: 'slot_reserved',
  BotCardDecisionDtoDecisionReasonEnum.needsMoreTime: 'needs_more_time',
  BotCardDecisionDtoDecisionReasonEnum.other: 'other',
  BotCardDecisionDtoDecisionReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
