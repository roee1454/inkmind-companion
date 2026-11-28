// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_password_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetPasswordDto _$SetPasswordDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SetPasswordDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['password']);
      final val = SetPasswordDto(
        password: $checkedConvert('password', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SetPasswordDtoToJson(SetPasswordDto instance) =>
    <String, dynamic>{'password': instance.password};
