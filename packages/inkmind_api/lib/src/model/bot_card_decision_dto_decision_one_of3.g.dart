// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of3.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf3 _$BotCardDecisionDtoDecisionOneOf3FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf3', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf3(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf3ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf3ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf3ToJson(
  BotCardDecisionDtoDecisionOneOf3 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf3ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf3ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf3ActionEnum.approve: 'approve',
  BotCardDecisionDtoDecisionOneOf3ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
