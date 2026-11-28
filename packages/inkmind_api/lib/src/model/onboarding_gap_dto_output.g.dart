// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_gap_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingGapDtoOutput _$OnboardingGapDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OnboardingGapDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['step', 'message']);
  final val = OnboardingGapDtoOutput(
    step: $checkedConvert('step', (v) => (v as num).toInt()),
    message: $checkedConvert('message', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$OnboardingGapDtoOutputToJson(
  OnboardingGapDtoOutput instance,
) => <String, dynamic>{'step': instance.step, 'message': instance.message};
