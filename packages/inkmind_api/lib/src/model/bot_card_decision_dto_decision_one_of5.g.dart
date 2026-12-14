// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of5.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf5 _$BotCardDecisionDtoDecisionOneOf5FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf5', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action', 'reason']);
  final val = BotCardDecisionDtoDecisionOneOf5(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf5ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf5ActionEnum.unknownDefaultOpenApi,
      ),
    ),
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf5ReasonEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf5ReasonEnum.unknownDefaultOpenApi,
      ),
    ),
    text: $checkedConvert('text', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf5ToJson(
  BotCardDecisionDtoDecisionOneOf5 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf5ActionEnumEnumMap[instance.action]!,
  'reason':
      _$BotCardDecisionDtoDecisionOneOf5ReasonEnumEnumMap[instance.reason]!,
  'text': ?instance.text,
};

const _$BotCardDecisionDtoDecisionOneOf5ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf5ActionEnum.reject: 'reject',
  BotCardDecisionDtoDecisionOneOf5ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$BotCardDecisionDtoDecisionOneOf5ReasonEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf5ReasonEnum.artistUnavailable:
      'artist_unavailable',
  BotCardDecisionDtoDecisionOneOf5ReasonEnum.slotReserved: 'slot_reserved',
  BotCardDecisionDtoDecisionOneOf5ReasonEnum.needsMoreTime: 'needs_more_time',
  BotCardDecisionDtoDecisionOneOf5ReasonEnum.other: 'other',
  BotCardDecisionDtoDecisionOneOf5ReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
