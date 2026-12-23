// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_dto_output_best_source.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsDtoOutputBestSource _$AnalyticsDtoOutputBestSourceFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsDtoOutputBestSource', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['source', 'inquiries', 'booked']);
  final val = AnalyticsDtoOutputBestSource(
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(
        _$AnalyticsDtoOutputBestSourceSource_EnumEnumMap,
        v,
        unknownValue:
            AnalyticsDtoOutputBestSourceSource_Enum.unknownDefaultOpenApi,
      ),
    ),
    inquiries: $checkedConvert('inquiries', (v) => (v as num).toInt()),
    booked: $checkedConvert('booked', (v) => (v as num).toInt()),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$AnalyticsDtoOutputBestSourceToJson(
  AnalyticsDtoOutputBestSource instance,
) => <String, dynamic>{
  'source': _$AnalyticsDtoOutputBestSourceSource_EnumEnumMap[instance.source_]!,
  'inquiries': instance.inquiries,
  'booked': instance.booked,
};

const _$AnalyticsDtoOutputBestSourceSource_EnumEnumMap = {
  AnalyticsDtoOutputBestSourceSource_Enum.instagram: 'instagram',
  AnalyticsDtoOutputBestSourceSource_Enum.tiktok: 'tiktok',
  AnalyticsDtoOutputBestSourceSource_Enum.facebook: 'facebook',
  AnalyticsDtoOutputBestSourceSource_Enum.google: 'google',
  AnalyticsDtoOutputBestSourceSource_Enum.website: 'website',
  AnalyticsDtoOutputBestSourceSource_Enum.referral: 'referral',
  AnalyticsDtoOutputBestSourceSource_Enum.walkIn: 'walk-in',
  AnalyticsDtoOutputBestSourceSource_Enum.other: 'other',
  AnalyticsDtoOutputBestSourceSource_Enum.unknown: 'unknown',
  AnalyticsDtoOutputBestSourceSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
