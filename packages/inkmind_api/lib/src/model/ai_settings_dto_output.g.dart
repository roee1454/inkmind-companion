// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_settings_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AiSettingsDtoOutput _$AiSettingsDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AiSettingsDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'aiEnabled',
          'temperature',
          'maxTokens',
          'systemInstructions',
        ],
      );
      final val = AiSettingsDtoOutput(
        aiEnabled: $checkedConvert('aiEnabled', (v) => v as bool),
        temperature: $checkedConvert('temperature', (v) => v as num),
        maxTokens: $checkedConvert('maxTokens', (v) => (v as num?)?.toInt()),
        systemInstructions: $checkedConvert(
          'systemInstructions',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$AiSettingsDtoOutputToJson(
  AiSettingsDtoOutput instance,
) => <String, dynamic>{
  'aiEnabled': instance.aiEnabled,
  'temperature': instance.temperature,
  'maxTokens': instance.maxTokens,
  'systemInstructions': instance.systemInstructions,
};
