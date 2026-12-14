// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_level_override_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotLevelOverrideDtoOutput _$BotLevelOverrideDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotLevelOverrideDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['level']);
  final val = BotLevelOverrideDtoOutput(
    level: $checkedConvert(
      'level',
      (v) => $enumDecodeNullable(
        _$BotLevelOverrideDtoOutputLevelEnumEnumMap,
        v,
        unknownValue: BotLevelOverrideDtoOutputLevelEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotLevelOverrideDtoOutputToJson(
  BotLevelOverrideDtoOutput instance,
) => <String, dynamic>{
  'level': _$BotLevelOverrideDtoOutputLevelEnumEnumMap[instance.level],
};

const _$BotLevelOverrideDtoOutputLevelEnumEnumMap = {
  BotLevelOverrideDtoOutputLevelEnum.off: 'off',
  BotLevelOverrideDtoOutputLevelEnum.supervised: 'supervised',
  BotLevelOverrideDtoOutputLevelEnum.free: 'free',
  BotLevelOverrideDtoOutputLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
