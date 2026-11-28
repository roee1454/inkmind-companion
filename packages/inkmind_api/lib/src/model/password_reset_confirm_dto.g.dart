// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_reset_confirm_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasswordResetConfirmDto _$PasswordResetConfirmDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasswordResetConfirmDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['token', 'password']);
  final val = PasswordResetConfirmDto(
    token: $checkedConvert('token', (v) => v as String),
    password: $checkedConvert('password', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$PasswordResetConfirmDtoToJson(
  PasswordResetConfirmDto instance,
) => <String, dynamic>{'token': instance.token, 'password': instance.password};
