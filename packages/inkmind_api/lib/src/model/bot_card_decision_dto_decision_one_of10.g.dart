// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of10.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf10 _$BotCardDecisionDtoDecisionOneOf10FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf10', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf10(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf10ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf10ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf10ToJson(
  BotCardDecisionDtoDecisionOneOf10 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf10ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf10ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf10ActionEnum.forfeit: 'forfeit',
  BotCardDecisionDtoDecisionOneOf10ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
