// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_staff_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateStaffResultDtoOutput _$CreateStaffResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateStaffResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['inviteUrl', 'emailSent', 'staff']);
  final val = CreateStaffResultDtoOutput(
    inviteUrl: $checkedConvert('inviteUrl', (v) => v as String),
    emailSent: $checkedConvert('emailSent', (v) => v as bool),
    staff: $checkedConvert(
      'staff',
      (v) =>
          CreateStaffResultDtoOutputStaff.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$CreateStaffResultDtoOutputToJson(
  CreateStaffResultDtoOutput instance,
) => <String, dynamic>{
  'inviteUrl': instance.inviteUrl,
  'emailSent': instance.emailSent,
  'staff': instance.staff.toJson(),
};
