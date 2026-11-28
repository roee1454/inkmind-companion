// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_summary_dto_output_artists_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsSummaryDtoOutputArtistsInner
_$AnalyticsSummaryDtoOutputArtistsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnalyticsSummaryDtoOutputArtistsInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'staffId',
          'name',
          'leadsCount',
          'bookedCount',
          'conversionRate',
          'revenueIls',
        ],
      );
      final val = AnalyticsSummaryDtoOutputArtistsInner(
        staffId: $checkedConvert('staffId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        leadsCount: $checkedConvert('leadsCount', (v) => (v as num).toInt()),
        bookedCount: $checkedConvert('bookedCount', (v) => (v as num).toInt()),
        conversionRate: $checkedConvert(
          'conversionRate',
          (v) => (v as num).toInt(),
        ),
        revenueIls: $checkedConvert('revenueIls', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$AnalyticsSummaryDtoOutputArtistsInnerToJson(
  AnalyticsSummaryDtoOutputArtistsInner instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'name': instance.name,
  'leadsCount': instance.leadsCount,
  'bookedCount': instance.bookedCount,
  'conversionRate': instance.conversionRate,
  'revenueIls': instance.revenueIls,
};
