// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of1.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf1 _$BotCardDecisionDtoDecisionOneOf1FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf1', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf1(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf1ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf1ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf1ToJson(
  BotCardDecisionDtoDecisionOneOf1 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf1ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf1ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf1ActionEnum.needsConsultation:
      'needs_consultation',
  BotCardDecisionDtoDecisionOneOf1ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
