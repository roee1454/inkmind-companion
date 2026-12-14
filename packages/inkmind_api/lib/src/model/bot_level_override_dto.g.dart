// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_level_override_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotLevelOverrideDto _$BotLevelOverrideDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BotLevelOverrideDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['level']);
      final val = BotLevelOverrideDto(
        level: $checkedConvert(
          'level',
          (v) => $enumDecodeNullable(
            _$BotLevelOverrideDtoLevelEnumEnumMap,
            v,
            unknownValue: BotLevelOverrideDtoLevelEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BotLevelOverrideDtoToJson(
  BotLevelOverrideDto instance,
) => <String, dynamic>{
  'level': _$BotLevelOverrideDtoLevelEnumEnumMap[instance.level],
};

const _$BotLevelOverrideDtoLevelEnumEnumMap = {
  BotLevelOverrideDtoLevelEnum.off: 'off',
  BotLevelOverrideDtoLevelEnum.supervised: 'supervised',
  BotLevelOverrideDtoLevelEnum.free: 'free',
  BotLevelOverrideDtoLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
