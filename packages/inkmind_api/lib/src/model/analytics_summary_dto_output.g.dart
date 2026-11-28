// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_summary_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsSummaryDtoOutput _$AnalyticsSummaryDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsSummaryDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'timeRange',
      'totalLeads',
      'totalBookedCustomers',
      'overallConversionRate',
      'totalRevenueIls',
      'sourceBreakdown',
      'funnel',
      'artists',
      'popularStyles',
      'health',
    ],
  );
  final val = AnalyticsSummaryDtoOutput(
    timeRange: $checkedConvert(
      'timeRange',
      (v) => $enumDecode(
        _$AnalyticsSummaryDtoOutputTimeRangeEnumEnumMap,
        v,
        unknownValue:
            AnalyticsSummaryDtoOutputTimeRangeEnum.unknownDefaultOpenApi,
      ),
    ),
    totalLeads: $checkedConvert('totalLeads', (v) => (v as num).toInt()),
    totalBookedCustomers: $checkedConvert(
      'totalBookedCustomers',
      (v) => (v as num).toInt(),
    ),
    overallConversionRate: $checkedConvert(
      'overallConversionRate',
      (v) => (v as num).toInt(),
    ),
    totalRevenueIls: $checkedConvert('totalRevenueIls', (v) => v as num),
    sourceBreakdown: $checkedConvert(
      'sourceBreakdown',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AnalyticsSummaryDtoOutputSourceBreakdownInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    funnel: $checkedConvert(
      'funnel',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AnalyticsSummaryDtoOutputFunnelInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    artists: $checkedConvert(
      'artists',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AnalyticsSummaryDtoOutputArtistsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    popularStyles: $checkedConvert(
      'popularStyles',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AnalyticsSummaryDtoOutputPopularStylesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    health: $checkedConvert(
      'health',
      (v) =>
          AnalyticsSummaryDtoOutputHealth.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsSummaryDtoOutputToJson(
  AnalyticsSummaryDtoOutput instance,
) => <String, dynamic>{
  'timeRange':
      _$AnalyticsSummaryDtoOutputTimeRangeEnumEnumMap[instance.timeRange]!,
  'totalLeads': instance.totalLeads,
  'totalBookedCustomers': instance.totalBookedCustomers,
  'overallConversionRate': instance.overallConversionRate,
  'totalRevenueIls': instance.totalRevenueIls,
  'sourceBreakdown': instance.sourceBreakdown.map((e) => e.toJson()).toList(),
  'funnel': instance.funnel.map((e) => e.toJson()).toList(),
  'artists': instance.artists.map((e) => e.toJson()).toList(),
  'popularStyles': instance.popularStyles.map((e) => e.toJson()).toList(),
  'health': instance.health.toJson(),
};

const _$AnalyticsSummaryDtoOutputTimeRangeEnumEnumMap = {
  AnalyticsSummaryDtoOutputTimeRangeEnum.n30d: '30d',
  AnalyticsSummaryDtoOutputTimeRangeEnum.thisMonth: 'this_month',
  AnalyticsSummaryDtoOutputTimeRangeEnum.lastMonth: 'last_month',
  AnalyticsSummaryDtoOutputTimeRangeEnum.all: 'all',
  AnalyticsSummaryDtoOutputTimeRangeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
