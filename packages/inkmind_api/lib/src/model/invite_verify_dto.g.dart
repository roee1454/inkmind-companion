// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_verify_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteVerifyDto _$InviteVerifyDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InviteVerifyDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['token']);
      final val = InviteVerifyDto(
        token: $checkedConvert('token', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$InviteVerifyDtoToJson(InviteVerifyDto instance) =>
    <String, dynamic>{'token': instance.token};
