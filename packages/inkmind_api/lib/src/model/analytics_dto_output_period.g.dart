// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_dto_output_period.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsDtoOutputPeriod _$AnalyticsDtoOutputPeriodFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsDtoOutputPeriod', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['from', 'to', 'days']);
  final val = AnalyticsDtoOutputPeriod(
    from: $checkedConvert('from', (v) => DateTime.parse(v as String)),
    to: $checkedConvert('to', (v) => DateTime.parse(v as String)),
    days: $checkedConvert('days', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsDtoOutputPeriodToJson(
  AnalyticsDtoOutputPeriod instance,
) => <String, dynamic>{
  'from': instance.from.toIso8601String(),
  'to': instance.to.toIso8601String(),
  'days': instance.days,
};
