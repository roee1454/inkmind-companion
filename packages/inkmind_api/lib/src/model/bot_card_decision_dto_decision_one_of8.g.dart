// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of8.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf8 _$BotCardDecisionDtoDecisionOneOf8FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf8', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf8(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf8ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf8ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf8ToJson(
  BotCardDecisionDtoDecisionOneOf8 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf8ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf8ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf8ActionEnum.willTalk: 'will_talk',
  BotCardDecisionDtoDecisionOneOf8ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
