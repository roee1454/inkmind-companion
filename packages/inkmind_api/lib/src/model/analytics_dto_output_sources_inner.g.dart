// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_dto_output_sources_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsDtoOutputSourcesInner _$AnalyticsDtoOutputSourcesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsDtoOutputSourcesInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['source', 'inquiries', 'booked']);
  final val = AnalyticsDtoOutputSourcesInner(
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(
        _$AnalyticsDtoOutputSourcesInnerSource_EnumEnumMap,
        v,
        unknownValue:
            AnalyticsDtoOutputSourcesInnerSource_Enum.unknownDefaultOpenApi,
      ),
    ),
    inquiries: $checkedConvert('inquiries', (v) => (v as num).toInt()),
    booked: $checkedConvert('booked', (v) => (v as num).toInt()),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$AnalyticsDtoOutputSourcesInnerToJson(
  AnalyticsDtoOutputSourcesInner instance,
) => <String, dynamic>{
  'source':
      _$AnalyticsDtoOutputSourcesInnerSource_EnumEnumMap[instance.source_]!,
  'inquiries': instance.inquiries,
  'booked': instance.booked,
};

const _$AnalyticsDtoOutputSourcesInnerSource_EnumEnumMap = {
  AnalyticsDtoOutputSourcesInnerSource_Enum.instagram: 'instagram',
  AnalyticsDtoOutputSourcesInnerSource_Enum.tiktok: 'tiktok',
  AnalyticsDtoOutputSourcesInnerSource_Enum.facebook: 'facebook',
  AnalyticsDtoOutputSourcesInnerSource_Enum.google: 'google',
  AnalyticsDtoOutputSourcesInnerSource_Enum.website: 'website',
  AnalyticsDtoOutputSourcesInnerSource_Enum.referral: 'referral',
  AnalyticsDtoOutputSourcesInnerSource_Enum.walkIn: 'walk-in',
  AnalyticsDtoOutputSourcesInnerSource_Enum.other: 'other',
  AnalyticsDtoOutputSourcesInnerSource_Enum.unknown: 'unknown',
  AnalyticsDtoOutputSourcesInnerSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
