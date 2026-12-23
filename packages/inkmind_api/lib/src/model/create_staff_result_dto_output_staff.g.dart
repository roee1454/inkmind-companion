// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_staff_result_dto_output_staff.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateStaffResultDtoOutputStaff _$CreateStaffResultDtoOutputStaffFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateStaffResultDtoOutputStaff', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'email',
      'phone',
      'role',
      'active',
      'portfolioUrl',
      'bio',
      'avatarUrl',
      'workHours',
      'invitePending',
      'inviteExpiresAt',
      'googleLinked',
      'notificationsEnabled',
      'notificationLevel',
      'createdAt',
    ],
  );
  final val = CreateStaffResultDtoOutputStaff(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String?),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(
        _$CreateStaffResultDtoOutputStaffRoleEnumEnumMap,
        v,
        unknownValue:
            CreateStaffResultDtoOutputStaffRoleEnum.unknownDefaultOpenApi,
      ),
    ),
    active: $checkedConvert('active', (v) => v as bool),
    portfolioUrl: $checkedConvert('portfolioUrl', (v) => v as String?),
    bio: $checkedConvert('bio', (v) => v as String?),
    avatarUrl: $checkedConvert('avatarUrl', (v) => v as String?),
    workHours: $checkedConvert(
      'workHours',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CreateStaffResultDtoOutputStaffWorkHoursInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    invitePending: $checkedConvert('invitePending', (v) => v as bool),
    inviteExpiresAt: $checkedConvert(
      'inviteExpiresAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    googleLinked: $checkedConvert('googleLinked', (v) => v as bool),
    notificationsEnabled: $checkedConvert(
      'notificationsEnabled',
      (v) => v as bool,
    ),
    notificationLevel: $checkedConvert(
      'notificationLevel',
      (v) => $enumDecode(
        _$CreateStaffResultDtoOutputStaffNotificationLevelEnumEnumMap,
        v,
        unknownValue: CreateStaffResultDtoOutputStaffNotificationLevelEnum
            .unknownDefaultOpenApi,
      ),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CreateStaffResultDtoOutputStaffToJson(
  CreateStaffResultDtoOutputStaff instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'role': _$CreateStaffResultDtoOutputStaffRoleEnumEnumMap[instance.role]!,
  'active': instance.active,
  'portfolioUrl': instance.portfolioUrl,
  'bio': instance.bio,
  'avatarUrl': instance.avatarUrl,
  'workHours': instance.workHours.map((e) => e.toJson()).toList(),
  'invitePending': instance.invitePending,
  'inviteExpiresAt': instance.inviteExpiresAt?.toIso8601String(),
  'googleLinked': instance.googleLinked,
  'notificationsEnabled': instance.notificationsEnabled,
  'notificationLevel':
      _$CreateStaffResultDtoOutputStaffNotificationLevelEnumEnumMap[instance
          .notificationLevel]!,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$CreateStaffResultDtoOutputStaffRoleEnumEnumMap = {
  CreateStaffResultDtoOutputStaffRoleEnum.owner: 'owner',
  CreateStaffResultDtoOutputStaffRoleEnum.admin: 'admin',
  CreateStaffResultDtoOutputStaffRoleEnum.staff: 'staff',
  CreateStaffResultDtoOutputStaffRoleEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CreateStaffResultDtoOutputStaffNotificationLevelEnumEnumMap = {
  CreateStaffResultDtoOutputStaffNotificationLevelEnum.mine: 'mine',
  CreateStaffResultDtoOutputStaffNotificationLevelEnum.system: 'system',
  CreateStaffResultDtoOutputStaffNotificationLevelEnum.everything: 'everything',
  CreateStaffResultDtoOutputStaffNotificationLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
