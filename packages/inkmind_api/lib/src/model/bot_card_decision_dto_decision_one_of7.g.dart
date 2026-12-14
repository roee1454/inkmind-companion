// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of7.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf7 _$BotCardDecisionDtoDecisionOneOf7FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf7', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf7(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf7ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf7ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf7ToJson(
  BotCardDecisionDtoDecisionOneOf7 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf7ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf7ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf7ActionEnum.unrelated: 'unrelated',
  BotCardDecisionDtoDecisionOneOf7ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
