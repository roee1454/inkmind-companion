// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_summary_dto_output_funnel_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsSummaryDtoOutputFunnelInner
_$AnalyticsSummaryDtoOutputFunnelInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsSummaryDtoOutputFunnelInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'label',
      'sublabel',
      'count',
      'percentOfTotal',
      'dropoffCount',
      'dropoffPercent',
    ],
  );
  final val = AnalyticsSummaryDtoOutputFunnelInner(
    id: $checkedConvert(
      'id',
      (v) => $enumDecode(
        _$AnalyticsSummaryDtoOutputFunnelInnerIdEnumEnumMap,
        v,
        unknownValue:
            AnalyticsSummaryDtoOutputFunnelInnerIdEnum.unknownDefaultOpenApi,
      ),
    ),
    label: $checkedConvert('label', (v) => v as String),
    sublabel: $checkedConvert('sublabel', (v) => v as String),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    percentOfTotal: $checkedConvert(
      'percentOfTotal',
      (v) => (v as num).toInt(),
    ),
    dropoffCount: $checkedConvert('dropoffCount', (v) => (v as num).toInt()),
    dropoffPercent: $checkedConvert(
      'dropoffPercent',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsSummaryDtoOutputFunnelInnerToJson(
  AnalyticsSummaryDtoOutputFunnelInner instance,
) => <String, dynamic>{
  'id': _$AnalyticsSummaryDtoOutputFunnelInnerIdEnumEnumMap[instance.id]!,
  'label': instance.label,
  'sublabel': instance.sublabel,
  'count': instance.count,
  'percentOfTotal': instance.percentOfTotal,
  'dropoffCount': instance.dropoffCount,
  'dropoffPercent': instance.dropoffPercent,
};

const _$AnalyticsSummaryDtoOutputFunnelInnerIdEnumEnumMap = {
  AnalyticsSummaryDtoOutputFunnelInnerIdEnum.leads: 'leads',
  AnalyticsSummaryDtoOutputFunnelInnerIdEnum.quote: 'quote',
  AnalyticsSummaryDtoOutputFunnelInnerIdEnum.booked: 'booked',
  AnalyticsSummaryDtoOutputFunnelInnerIdEnum.completed: 'completed',
  AnalyticsSummaryDtoOutputFunnelInnerIdEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
