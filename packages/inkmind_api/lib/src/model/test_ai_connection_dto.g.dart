// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'test_ai_connection_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TestAiConnectionDto _$TestAiConnectionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TestAiConnectionDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['temperature']);
      final val = TestAiConnectionDto(
        temperature: $checkedConvert('temperature', (v) => v as num),
        maxTokens: $checkedConvert('maxTokens', (v) => (v as num?)?.toInt()),
      );
      return val;
    });

Map<String, dynamic> _$TestAiConnectionDtoToJson(
  TestAiConnectionDto instance,
) => <String, dynamic>{
  'temperature': instance.temperature,
  'maxTokens': ?instance.maxTokens,
};
