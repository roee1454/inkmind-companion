// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of6.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf6 _$BotCardDecisionDtoDecisionOneOf6FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf6', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf6(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf6ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf6ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf6ToJson(
  BotCardDecisionDtoDecisionOneOf6 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf6ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf6ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf6ActionEnum.verify: 'verify',
  BotCardDecisionDtoDecisionOneOf6ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
