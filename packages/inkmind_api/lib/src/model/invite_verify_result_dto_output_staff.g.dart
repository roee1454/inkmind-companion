// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_verify_result_dto_output_staff.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteVerifyResultDtoOutputStaff _$InviteVerifyResultDtoOutputStaffFromJson(
  Map<String, dynamic> json,
) =>
    $checkedCreate('InviteVerifyResultDtoOutputStaff', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'email', 'role']);
      final val = InviteVerifyResultDtoOutputStaff(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$InviteVerifyResultDtoOutputStaffRoleEnumEnumMap,
            v,
            unknownValue:
                InviteVerifyResultDtoOutputStaffRoleEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$InviteVerifyResultDtoOutputStaffToJson(
  InviteVerifyResultDtoOutputStaff instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'role': _$InviteVerifyResultDtoOutputStaffRoleEnumEnumMap[instance.role]!,
};

const _$InviteVerifyResultDtoOutputStaffRoleEnumEnumMap = {
  InviteVerifyResultDtoOutputStaffRoleEnum.owner: 'owner',
  InviteVerifyResultDtoOutputStaffRoleEnum.admin: 'admin',
  InviteVerifyResultDtoOutputStaffRoleEnum.staff: 'staff',
  InviteVerifyResultDtoOutputStaffRoleEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
