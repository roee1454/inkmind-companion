// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_summary_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentSummaryResultDtoOutput _$AppointmentSummaryResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentSummaryResultDtoOutput', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['summary']);
  final val = AppointmentSummaryResultDtoOutput(
    summary: $checkedConvert(
      'summary',
      (v) => v == null
          ? null
          : AppointmentSummaryResultDtoOutputSummary.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$AppointmentSummaryResultDtoOutputToJson(
  AppointmentSummaryResultDtoOutput instance,
) => <String, dynamic>{'summary': instance.summary?.toJson()};
