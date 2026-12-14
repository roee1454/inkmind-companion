// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dev_reset_input_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DevResetInputDto _$DevResetInputDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DevResetInputDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['scope']);
      final val = DevResetInputDto(
        scope: $checkedConvert(
          'scope',
          (v) => $enumDecode(
            _$DevResetInputDtoScopeEnumEnumMap,
            v,
            unknownValue: DevResetInputDtoScopeEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DevResetInputDtoToJson(DevResetInputDto instance) =>
    <String, dynamic>{
      'scope': _$DevResetInputDtoScopeEnumEnumMap[instance.scope]!,
    };

const _$DevResetInputDtoScopeEnumEnumMap = {
  DevResetInputDtoScopeEnum.conversations: 'conversations',
  DevResetInputDtoScopeEnum.customers: 'customers',
  DevResetInputDtoScopeEnum.appointments: 'appointments',
  DevResetInputDtoScopeEnum.projects: 'projects',
  DevResetInputDtoScopeEnum.payments: 'payments',
  DevResetInputDtoScopeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
