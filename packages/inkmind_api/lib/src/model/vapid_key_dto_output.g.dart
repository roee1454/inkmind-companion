// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vapid_key_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VapidKeyDtoOutput _$VapidKeyDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VapidKeyDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['publicKey']);
      final val = VapidKeyDtoOutput(
        publicKey: $checkedConvert('publicKey', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$VapidKeyDtoOutputToJson(VapidKeyDtoOutput instance) =>
    <String, dynamic>{'publicKey': instance.publicKey};
