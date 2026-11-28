// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_dto_output_staff.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionDtoOutputStaff _$SessionDtoOutputStaffFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SessionDtoOutputStaff', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'email', 'phone', 'role', 'isAdmin'],
  );
  final val = SessionDtoOutputStaff(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String?),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(
        _$SessionDtoOutputStaffRoleEnumEnumMap,
        v,
        unknownValue: SessionDtoOutputStaffRoleEnum.unknownDefaultOpenApi,
      ),
    ),
    isAdmin: $checkedConvert('isAdmin', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$SessionDtoOutputStaffToJson(
  SessionDtoOutputStaff instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'role': _$SessionDtoOutputStaffRoleEnumEnumMap[instance.role]!,
  'isAdmin': instance.isAdmin,
};

const _$SessionDtoOutputStaffRoleEnumEnumMap = {
  SessionDtoOutputStaffRoleEnum.owner: 'owner',
  SessionDtoOutputStaffRoleEnum.admin: 'admin',
  SessionDtoOutputStaffRoleEnum.staff: 'staff',
  SessionDtoOutputStaffRoleEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
