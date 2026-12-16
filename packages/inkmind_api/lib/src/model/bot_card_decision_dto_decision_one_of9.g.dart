// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of9.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf9 _$BotCardDecisionDtoDecisionOneOf9FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf9', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action']);
  final val = BotCardDecisionDtoDecisionOneOf9(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf9ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf9ActionEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf9ToJson(
  BotCardDecisionDtoDecisionOneOf9 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf9ActionEnumEnumMap[instance.action]!,
};

const _$BotCardDecisionDtoDecisionOneOf9ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf9ActionEnum.refund: 'refund',
  BotCardDecisionDtoDecisionOneOf9ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
