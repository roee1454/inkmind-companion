// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dev_tools_status_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DevToolsStatusDtoOutput _$DevToolsStatusDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DevToolsStatusDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['enabled']);
  final val = DevToolsStatusDtoOutput(
    enabled: $checkedConvert('enabled', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$DevToolsStatusDtoOutputToJson(
  DevToolsStatusDtoOutput instance,
) => <String, dynamic>{'enabled': instance.enabled};
