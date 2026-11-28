// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connect_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectResultDtoOutput _$ConnectResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConnectResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['authUrl']);
  final val = ConnectResultDtoOutput(
    authUrl: $checkedConvert('authUrl', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ConnectResultDtoOutputToJson(
  ConnectResultDtoOutput instance,
) => <String, dynamic>{'authUrl': instance.authUrl};
