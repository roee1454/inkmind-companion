// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dev_reset_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DevResetResultDtoOutput _$DevResetResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DevResetResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['scope', 'deleted']);
  final val = DevResetResultDtoOutput(
    scope: $checkedConvert(
      'scope',
      (v) => $enumDecode(
        _$DevResetResultDtoOutputScopeEnumEnumMap,
        v,
        unknownValue: DevResetResultDtoOutputScopeEnum.unknownDefaultOpenApi,
      ),
    ),
    deleted: $checkedConvert('deleted', (v) => Map<String, int>.from(v as Map)),
  );
  return val;
});

Map<String, dynamic> _$DevResetResultDtoOutputToJson(
  DevResetResultDtoOutput instance,
) => <String, dynamic>{
  'scope': _$DevResetResultDtoOutputScopeEnumEnumMap[instance.scope]!,
  'deleted': instance.deleted,
};

const _$DevResetResultDtoOutputScopeEnumEnumMap = {
  DevResetResultDtoOutputScopeEnum.conversations: 'conversations',
  DevResetResultDtoOutputScopeEnum.customers: 'customers',
  DevResetResultDtoOutputScopeEnum.appointments: 'appointments',
  DevResetResultDtoOutputScopeEnum.projects: 'projects',
  DevResetResultDtoOutputScopeEnum.payments: 'payments',
  DevResetResultDtoOutputScopeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
