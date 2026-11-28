// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteResultDtoOutput _$InviteResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('InviteResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['inviteUrl', 'emailSent']);
  final val = InviteResultDtoOutput(
    inviteUrl: $checkedConvert('inviteUrl', (v) => v as String),
    emailSent: $checkedConvert('emailSent', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$InviteResultDtoOutputToJson(
  InviteResultDtoOutput instance,
) => <String, dynamic>{
  'inviteUrl': instance.inviteUrl,
  'emailSent': instance.emailSent,
};
