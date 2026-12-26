// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of13.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf13 _$BotCardDecisionDtoDecisionOneOf13FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf13', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf13(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf13ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf13ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf13ToJson(
  BotCardDecisionDtoDecisionOneOf13 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf13ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf13ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf13ActionEnum.noShow: 'no_show',
  BotCardDecisionDtoDecisionOneOf13ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
