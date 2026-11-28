// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_summary_dto_output_health.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsSummaryDtoOutputHealth _$AnalyticsSummaryDtoOutputHealthFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsSummaryDtoOutputHealth', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'avgTimeToBookHours',
      'cancellationRate',
      'cancelledAppointmentsCount',
      'sketchAppointmentsCount',
      'tattooAppointmentsCount',
      'humanTakeoverRate',
    ],
  );
  final val = AnalyticsSummaryDtoOutputHealth(
    avgTimeToBookHours: $checkedConvert(
      'avgTimeToBookHours',
      (v) => (v as num).toInt(),
    ),
    cancellationRate: $checkedConvert(
      'cancellationRate',
      (v) => (v as num).toInt(),
    ),
    cancelledAppointmentsCount: $checkedConvert(
      'cancelledAppointmentsCount',
      (v) => (v as num).toInt(),
    ),
    sketchAppointmentsCount: $checkedConvert(
      'sketchAppointmentsCount',
      (v) => (v as num).toInt(),
    ),
    tattooAppointmentsCount: $checkedConvert(
      'tattooAppointmentsCount',
      (v) => (v as num).toInt(),
    ),
    humanTakeoverRate: $checkedConvert(
      'humanTakeoverRate',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsSummaryDtoOutputHealthToJson(
  AnalyticsSummaryDtoOutputHealth instance,
) => <String, dynamic>{
  'avgTimeToBookHours': instance.avgTimeToBookHours,
  'cancellationRate': instance.cancellationRate,
  'cancelledAppointmentsCount': instance.cancelledAppointmentsCount,
  'sketchAppointmentsCount': instance.sketchAppointmentsCount,
  'tattooAppointmentsCount': instance.tattooAppointmentsCount,
  'humanTakeoverRate': instance.humanTakeoverRate,
};
