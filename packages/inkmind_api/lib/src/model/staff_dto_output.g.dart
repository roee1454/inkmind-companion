// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffDtoOutput _$StaffDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StaffDtoOutput', json, ($checkedConvert) {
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
  final val = StaffDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    email: $checkedConvert('email', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String?),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(
        _$StaffDtoOutputRoleEnumEnumMap,
        v,
        unknownValue: StaffDtoOutputRoleEnum.unknownDefaultOpenApi,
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
        _$StaffDtoOutputNotificationLevelEnumEnumMap,
        v,
        unknownValue: StaffDtoOutputNotificationLevelEnum.unknownDefaultOpenApi,
      ),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$StaffDtoOutputToJson(
  StaffDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'role': _$StaffDtoOutputRoleEnumEnumMap[instance.role]!,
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
      _$StaffDtoOutputNotificationLevelEnumEnumMap[instance.notificationLevel]!,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$StaffDtoOutputRoleEnumEnumMap = {
  StaffDtoOutputRoleEnum.owner: 'owner',
  StaffDtoOutputRoleEnum.admin: 'admin',
  StaffDtoOutputRoleEnum.staff: 'staff',
  StaffDtoOutputRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$StaffDtoOutputNotificationLevelEnumEnumMap = {
  StaffDtoOutputNotificationLevelEnum.mine: 'mine',
  StaffDtoOutputNotificationLevelEnum.system: 'system',
  StaffDtoOutputNotificationLevelEnum.everything: 'everything',
  StaffDtoOutputNotificationLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
