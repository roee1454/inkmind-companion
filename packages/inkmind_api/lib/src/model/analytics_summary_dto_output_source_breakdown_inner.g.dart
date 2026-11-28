// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_summary_dto_output_source_breakdown_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsSummaryDtoOutputSourceBreakdownInner
_$AnalyticsSummaryDtoOutputSourceBreakdownInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsSummaryDtoOutputSourceBreakdownInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'source',
      'label',
      'count',
      'percent',
      'bookedCount',
      'conversionRate',
      'revenueIls',
    ],
  );
  final val = AnalyticsSummaryDtoOutputSourceBreakdownInner(
    source_: $checkedConvert('source', (v) => v as String),
    label: $checkedConvert('label', (v) => v as String),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    percent: $checkedConvert('percent', (v) => (v as num).toInt()),
    bookedCount: $checkedConvert('bookedCount', (v) => (v as num).toInt()),
    conversionRate: $checkedConvert(
      'conversionRate',
      (v) => (v as num).toInt(),
    ),
    revenueIls: $checkedConvert('revenueIls', (v) => v as num),
    isTopConverting: $checkedConvert('isTopConverting', (v) => v as bool?),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$AnalyticsSummaryDtoOutputSourceBreakdownInnerToJson(
  AnalyticsSummaryDtoOutputSourceBreakdownInner instance,
) => <String, dynamic>{
  'source': instance.source_,
  'label': instance.label,
  'count': instance.count,
  'percent': instance.percent,
  'bookedCount': instance.bookedCount,
  'conversionRate': instance.conversionRate,
  'revenueIls': instance.revenueIls,
  'isTopConverting': ?instance.isTopConverting,
};
