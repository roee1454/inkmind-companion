// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf _$BotCardDecisionDtoDecisionOneOfFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['action', 'estimate']);
  final val = BotCardDecisionDtoDecisionOneOf(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOfActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOfActionEnum.unknownDefaultOpenApi,
      ),
    ),
    estimate: $checkedConvert(
      'estimate',
      (v) => BotCardDecisionDtoDecisionOneOfEstimate.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOfToJson(
  BotCardDecisionDtoDecisionOneOf instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOfActionEnumEnumMap[instance.action]!,
  'estimate': instance.estimate.toJson(),
};

const _$BotCardDecisionDtoDecisionOneOfActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOfActionEnum.estimate: 'estimate',
  BotCardDecisionDtoDecisionOneOfActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
