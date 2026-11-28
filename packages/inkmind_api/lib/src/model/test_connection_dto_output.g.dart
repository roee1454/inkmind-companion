// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'test_connection_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TestConnectionDtoOutput _$TestConnectionDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TestConnectionDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['displayPhoneNumber', 'verifiedName']);
  final val = TestConnectionDtoOutput(
    displayPhoneNumber: $checkedConvert(
      'displayPhoneNumber',
      (v) => v as String,
    ),
    verifiedName: $checkedConvert('verifiedName', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$TestConnectionDtoOutputToJson(
  TestConnectionDtoOutput instance,
) => <String, dynamic>{
  'displayPhoneNumber': instance.displayPhoneNumber,
  'verifiedName': instance.verifiedName,
};
