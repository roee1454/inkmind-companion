// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'test_push_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TestPushResultDtoOutput _$TestPushResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TestPushResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['sent']);
  final val = TestPushResultDtoOutput(
    sent: $checkedConvert('sent', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$TestPushResultDtoOutputToJson(
  TestPushResultDtoOutput instance,
) => <String, dynamic>{'sent': instance.sent};
