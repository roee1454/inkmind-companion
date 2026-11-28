// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'code_verify_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CodeVerifyDto _$CodeVerifyDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CodeVerifyDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['email', 'code']);
      final val = CodeVerifyDto(
        email: $checkedConvert('email', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CodeVerifyDtoToJson(CodeVerifyDto instance) =>
    <String, dynamic>{'email': instance.email, 'code': instance.code};
