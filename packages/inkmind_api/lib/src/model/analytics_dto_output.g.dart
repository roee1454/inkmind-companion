// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsDtoOutput _$AnalyticsDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnalyticsDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'period',
          'inquiries',
          'simulatedExcluded',
          'journey',
          'sources',
          'bestSource',
          'stops',
          'artists',
          'styles',
        ],
      );
      final val = AnalyticsDtoOutput(
        period: $checkedConvert(
          'period',
          (v) => AnalyticsDtoOutputPeriod.fromJson(v as Map<String, dynamic>),
        ),
        inquiries: $checkedConvert('inquiries', (v) => (v as num).toInt()),
        simulatedExcluded: $checkedConvert(
          'simulatedExcluded',
          (v) => (v as num).toInt(),
        ),
        journey: $checkedConvert(
          'journey',
          (v) => AnalyticsDtoOutputJourney.fromJson(v as Map<String, dynamic>),
        ),
        sources: $checkedConvert(
          'sources',
          (v) => (v as List<dynamic>)
              .map(
                (e) => AnalyticsDtoOutputSourcesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        bestSource: $checkedConvert(
          'bestSource',
          (v) => v == null
              ? null
              : AnalyticsDtoOutputBestSource.fromJson(
                  v as Map<String, dynamic>,
                ),
        ),
        stops: $checkedConvert(
          'stops',
          (v) => (v as List<dynamic>)
              .map(
                (e) => AnalyticsDtoOutputStopsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        artists: $checkedConvert(
          'artists',
          (v) => (v as List<dynamic>)
              .map(
                (e) => AnalyticsDtoOutputArtistsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        styles: $checkedConvert(
          'styles',
          (v) => (v as List<dynamic>)
              .map(
                (e) => AnalyticsDtoOutputStylesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnalyticsDtoOutputToJson(AnalyticsDtoOutput instance) =>
    <String, dynamic>{
      'period': instance.period.toJson(),
      'inquiries': instance.inquiries,
      'simulatedExcluded': instance.simulatedExcluded,
      'journey': instance.journey.toJson(),
      'sources': instance.sources.map((e) => e.toJson()).toList(),
      'bestSource': instance.bestSource?.toJson(),
      'stops': instance.stops.map((e) => e.toJson()).toList(),
      'artists': instance.artists.map((e) => e.toJson()).toList(),
      'styles': instance.styles.map((e) => e.toJson()).toList(),
    };
