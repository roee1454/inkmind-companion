// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_staff_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateStaffDto _$UpdateStaffDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateStaffDto', json, ($checkedConvert) {
      final val = UpdateStaffDto(
        name: $checkedConvert('name', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String?),
        role: $checkedConvert(
          'role',
          (v) => $enumDecodeNullable(
            _$UpdateStaffDtoRoleEnumEnumMap,
            v,
            unknownValue: UpdateStaffDtoRoleEnum.unknownDefaultOpenApi,
          ),
        ),
        active: $checkedConvert('active', (v) => v as bool?),
        portfolioUrl: $checkedConvert('portfolioUrl', (v) => v as String?),
        bio: $checkedConvert('bio', (v) => v as String?),
        workHours: $checkedConvert(
          'workHours',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => UpdateStaffDtoWorkHoursInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        notificationsEnabled: $checkedConvert(
          'notificationsEnabled',
          (v) => v as bool?,
        ),
        notificationLevel: $checkedConvert(
          'notificationLevel',
          (v) => $enumDecodeNullable(
            _$UpdateStaffDtoNotificationLevelEnumEnumMap,
            v,
            unknownValue:
                UpdateStaffDtoNotificationLevelEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpdateStaffDtoToJson(
  UpdateStaffDto instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'phone': ?instance.phone,
  'role': ?_$UpdateStaffDtoRoleEnumEnumMap[instance.role],
  'active': ?instance.active,
  'portfolioUrl': ?instance.portfolioUrl,
  'bio': ?instance.bio,
  'workHours': ?instance.workHours?.map((e) => e.toJson()).toList(),
  'notificationsEnabled': ?instance.notificationsEnabled,
  'notificationLevel':
      ?_$UpdateStaffDtoNotificationLevelEnumEnumMap[instance.notificationLevel],
};

const _$UpdateStaffDtoRoleEnumEnumMap = {
  UpdateStaffDtoRoleEnum.owner: 'owner',
  UpdateStaffDtoRoleEnum.admin: 'admin',
  UpdateStaffDtoRoleEnum.staff: 'staff',
  UpdateStaffDtoRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$UpdateStaffDtoNotificationLevelEnumEnumMap = {
  UpdateStaffDtoNotificationLevelEnum.mine: 'mine',
  UpdateStaffDtoNotificationLevelEnum.system: 'system',
  UpdateStaffDtoNotificationLevelEnum.everything: 'everything',
  UpdateStaffDtoNotificationLevelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
