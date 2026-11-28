// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_verify_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteVerifyResultDtoOutput _$InviteVerifyResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('InviteVerifyResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['valid']);
  final val = InviteVerifyResultDtoOutput(
    valid: $checkedConvert('valid', (v) => v as bool),
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecodeNullable(
        _$InviteVerifyResultDtoOutputReasonEnumEnumMap,
        v,
        unknownValue:
            InviteVerifyResultDtoOutputReasonEnum.unknownDefaultOpenApi,
      ),
    ),
    staff: $checkedConvert(
      'staff',
      (v) => v == null
          ? null
          : InviteVerifyResultDtoOutputStaff.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$InviteVerifyResultDtoOutputToJson(
  InviteVerifyResultDtoOutput instance,
) => <String, dynamic>{
  'valid': instance.valid,
  'reason': ?_$InviteVerifyResultDtoOutputReasonEnumEnumMap[instance.reason],
  'staff': ?instance.staff?.toJson(),
};

const _$InviteVerifyResultDtoOutputReasonEnumEnumMap = {
  InviteVerifyResultDtoOutputReasonEnum.notFound: 'not_found',
  InviteVerifyResultDtoOutputReasonEnum.alreadyAccepted: 'already_accepted',
  InviteVerifyResultDtoOutputReasonEnum.expired: 'expired',
  InviteVerifyResultDtoOutputReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
