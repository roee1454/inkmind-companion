// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'code_requested_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CodeRequestedDtoOutput _$CodeRequestedDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CodeRequestedDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['resendAfterSeconds']);
  final val = CodeRequestedDtoOutput(
    resendAfterSeconds: $checkedConvert(
      'resendAfterSeconds',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CodeRequestedDtoOutputToJson(
  CodeRequestedDtoOutput instance,
) => <String, dynamic>{'resendAfterSeconds': instance.resendAfterSeconds};
