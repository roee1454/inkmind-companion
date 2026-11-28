// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionDtoOutput _$SessionDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SessionDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['accessToken', 'expiresIn', 'staff'],
      );
      final val = SessionDtoOutput(
        accessToken: $checkedConvert('accessToken', (v) => v as String),
        refreshToken: $checkedConvert('refreshToken', (v) => v as String?),
        expiresIn: $checkedConvert('expiresIn', (v) => (v as num).toInt()),
        staff: $checkedConvert(
          'staff',
          (v) => SessionDtoOutputStaff.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SessionDtoOutputToJson(SessionDtoOutput instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'refreshToken': ?instance.refreshToken,
      'expiresIn': instance.expiresIn,
      'staff': instance.staff.toJson(),
    };
