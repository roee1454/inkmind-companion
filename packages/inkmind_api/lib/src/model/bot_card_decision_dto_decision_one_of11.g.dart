// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of11.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf11 _$BotCardDecisionDtoDecisionOneOf11FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf11', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf11(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf11ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf11ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf11ToJson(
  BotCardDecisionDtoDecisionOneOf11 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf11ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf11ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf11ActionEnum.credit: 'credit',
  BotCardDecisionDtoDecisionOneOf11ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
