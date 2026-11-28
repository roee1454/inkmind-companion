// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_staff_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateStaffDto _$CreateStaffDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateStaffDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'email']);
      final val = CreateStaffDto(
        name: $checkedConvert('name', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecodeNullable(
            _$CreateStaffDtoRoleEnumEnumMap,
            v,
            unknownValue: CreateStaffDtoRoleEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateStaffDtoToJson(CreateStaffDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'role': ?_$CreateStaffDtoRoleEnumEnumMap[instance.role],
    };

const _$CreateStaffDtoRoleEnumEnumMap = {
  CreateStaffDtoRoleEnum.owner: 'owner',
  CreateStaffDtoRoleEnum.admin: 'admin',
  CreateStaffDtoRoleEnum.staff: 'staff',
  CreateStaffDtoRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
