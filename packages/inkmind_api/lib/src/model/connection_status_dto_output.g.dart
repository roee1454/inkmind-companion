// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_status_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectionStatusDtoOutput _$ConnectionStatusDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConnectionStatusDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['configured']);
  final val = ConnectionStatusDtoOutput(
    configured: $checkedConvert('configured', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ConnectionStatusDtoOutputToJson(
  ConnectionStatusDtoOutput instance,
) => <String, dynamic>{'configured': instance.configured};
