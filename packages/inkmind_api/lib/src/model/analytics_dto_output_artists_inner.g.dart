// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_dto_output_artists_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsDtoOutputArtistsInner _$AnalyticsDtoOutputArtistsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsDtoOutputArtistsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['staffId', 'name', 'inquiries', 'booked'],
  );
  final val = AnalyticsDtoOutputArtistsInner(
    staffId: $checkedConvert('staffId', (v) => v as String?),
    name: $checkedConvert('name', (v) => v as String?),
    inquiries: $checkedConvert('inquiries', (v) => (v as num).toInt()),
    booked: $checkedConvert('booked', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsDtoOutputArtistsInnerToJson(
  AnalyticsDtoOutputArtistsInner instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'name': instance.name,
  'inquiries': instance.inquiries,
  'booked': instance.booked,
};
