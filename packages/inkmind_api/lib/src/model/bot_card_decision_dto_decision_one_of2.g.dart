// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf2 _$BotCardDecisionDtoDecisionOneOf2FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf2', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf2(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf2ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf2ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf2ToJson(
  BotCardDecisionDtoDecisionOneOf2 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf2ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf2ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf2ActionEnum.decline: 'decline',
  BotCardDecisionDtoDecisionOneOf2ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
