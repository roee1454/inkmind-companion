// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_staff_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionStaffDtoOutput _$SessionStaffDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SessionStaffDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'email', 'phone', 'role', 'isAdmin'],
  );
  final val = SessionStaffDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String?),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(
        _$SessionStaffDtoOutputRoleEnumEnumMap,
        v,
        unknownValue: SessionStaffDtoOutputRoleEnum.unknownDefaultOpenApi,
      ),
    ),
    isAdmin: $checkedConvert('isAdmin', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$SessionStaffDtoOutputToJson(
  SessionStaffDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'role': _$SessionStaffDtoOutputRoleEnumEnumMap[instance.role]!,
  'isAdmin': instance.isAdmin,
};

const _$SessionStaffDtoOutputRoleEnumEnumMap = {
  SessionStaffDtoOutputRoleEnum.owner: 'owner',
  SessionStaffDtoOutputRoleEnum.admin: 'admin',
  SessionStaffDtoOutputRoleEnum.staff: 'staff',
  SessionStaffDtoOutputRoleEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
