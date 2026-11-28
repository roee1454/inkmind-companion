// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bootstrap_status_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BootstrapStatusDtoOutput _$BootstrapStatusDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BootstrapStatusDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['needsBootstrap']);
  final val = BootstrapStatusDtoOutput(
    needsBootstrap: $checkedConvert('needsBootstrap', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BootstrapStatusDtoOutputToJson(
  BootstrapStatusDtoOutput instance,
) => <String, dynamic>{'needsBootstrap': instance.needsBootstrap};
