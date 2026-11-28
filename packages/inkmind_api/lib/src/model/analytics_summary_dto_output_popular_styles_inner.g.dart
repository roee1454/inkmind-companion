// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_summary_dto_output_popular_styles_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsSummaryDtoOutputPopularStylesInner
_$AnalyticsSummaryDtoOutputPopularStylesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsSummaryDtoOutputPopularStylesInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['styleKey', 'label', 'count', 'percent'],
  );
  final val = AnalyticsSummaryDtoOutputPopularStylesInner(
    styleKey: $checkedConvert('styleKey', (v) => v as String),
    label: $checkedConvert('label', (v) => v as String),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    percent: $checkedConvert('percent', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsSummaryDtoOutputPopularStylesInnerToJson(
  AnalyticsSummaryDtoOutputPopularStylesInner instance,
) => <String, dynamic>{
  'styleKey': instance.styleKey,
  'label': instance.label,
  'count': instance.count,
  'percent': instance.percent,
};
