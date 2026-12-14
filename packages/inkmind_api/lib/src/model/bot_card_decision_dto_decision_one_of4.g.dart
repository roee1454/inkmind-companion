// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of4.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOf4 _$BotCardDecisionDtoDecisionOneOf4FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardDecisionDtoDecisionOneOf4', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['action', 'start']);
  final val = BotCardDecisionDtoDecisionOneOf4(
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$BotCardDecisionDtoDecisionOneOf4ActionEnumEnumMap,
        v,
        unknownValue:
            BotCardDecisionDtoDecisionOneOf4ActionEnum.unknownDefaultOpenApi,
      ),
    ),
    start: $checkedConvert('start', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOf4ToJson(
  BotCardDecisionDtoDecisionOneOf4 instance,
) => <String, dynamic>{
  'action':
      _$BotCardDecisionDtoDecisionOneOf4ActionEnumEnumMap[instance.action]!,
  'start': instance.start.toIso8601String(),
};

const _$BotCardDecisionDtoDecisionOneOf4ActionEnumEnumMap = {
  BotCardDecisionDtoDecisionOneOf4ActionEnum.proposeSlot: 'propose_slot',
  BotCardDecisionDtoDecisionOneOf4ActionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
