// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approve_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApproveResultDtoOutput _$ApproveResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ApproveResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['redirectUrl']);
  final val = ApproveResultDtoOutput(
    redirectUrl: $checkedConvert('redirectUrl', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ApproveResultDtoOutputToJson(
  ApproveResultDtoOutput instance,
) => <String, dynamic>{'redirectUrl': instance.redirectUrl};
