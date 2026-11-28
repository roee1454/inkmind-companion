// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_accept_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteAcceptDto _$InviteAcceptDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InviteAcceptDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['token', 'phone']);
      final val = InviteAcceptDto(
        token: $checkedConvert('token', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$InviteAcceptDtoToJson(InviteAcceptDto instance) =>
    <String, dynamic>{'token': instance.token, 'phone': instance.phone};
