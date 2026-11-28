// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_ai_settings_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateAiSettingsDto _$UpdateAiSettingsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateAiSettingsDto', json, ($checkedConvert) {
      final val = UpdateAiSettingsDto(
        aiEnabled: $checkedConvert('aiEnabled', (v) => v as bool?),
        temperature: $checkedConvert('temperature', (v) => v as num?),
        maxTokens: $checkedConvert('maxTokens', (v) => (v as num?)?.toInt()),
        systemInstructions: $checkedConvert(
          'systemInstructions',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpdateAiSettingsDtoToJson(
  UpdateAiSettingsDto instance,
) => <String, dynamic>{
  'aiEnabled': ?instance.aiEnabled,
  'temperature': ?instance.temperature,
  'maxTokens': ?instance.maxTokens,
  'systemInstructions': ?instance.systemInstructions,
};
