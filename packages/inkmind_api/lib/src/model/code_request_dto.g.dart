// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'code_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CodeRequestDto _$CodeRequestDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CodeRequestDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['email']);
      final val = CodeRequestDto(
        email: $checkedConvert('email', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CodeRequestDtoToJson(CodeRequestDto instance) =>
    <String, dynamic>{'email': instance.email};
