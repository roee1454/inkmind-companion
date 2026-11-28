// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_reset_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasswordResetRequestDto _$PasswordResetRequestDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasswordResetRequestDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['email']);
  final val = PasswordResetRequestDto(
    email: $checkedConvert('email', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$PasswordResetRequestDtoToJson(
  PasswordResetRequestDto instance,
) => <String, dynamic>{'email': instance.email};
