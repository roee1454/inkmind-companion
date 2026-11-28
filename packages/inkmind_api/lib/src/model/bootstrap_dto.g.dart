// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bootstrap_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BootstrapDto _$BootstrapDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BootstrapDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'email', 'phone', 'code']);
      final val = BootstrapDto(
        name: $checkedConvert('name', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$BootstrapDtoToJson(BootstrapDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'code': instance.code,
    };
