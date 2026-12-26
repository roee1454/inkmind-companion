// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of12.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf12 _$BotCardDecisionDtoDecisionOneOf12FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf12', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf12(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf12ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf12ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf12ToJson(
  BotCardDecisionDtoDecisionOneOf12 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf12ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf12ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf12ActionEnum.arrived: 'arrived',
  BotCardDecisionDtoDecisionOneOf12ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
