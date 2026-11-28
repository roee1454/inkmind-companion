// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'test_ai_connection_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TestAiConnectionResultDtoOutput _$TestAiConnectionResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TestAiConnectionResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['sample']);
  final val = TestAiConnectionResultDtoOutput(
    sample: $checkedConvert('sample', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$TestAiConnectionResultDtoOutputToJson(
  TestAiConnectionResultDtoOutput instance,
) => <String, dynamic>{'sample': instance.sample};
