// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_dto_output_journey.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsDtoOutputJourney _$AnalyticsDtoOutputJourneyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsDtoOutputJourney', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['asked', 'quoted', 'reserved', 'booked'],
  );
  final val = AnalyticsDtoOutputJourney(
    asked: $checkedConvert('asked', (v) => (v as num).toInt()),
    quoted: $checkedConvert('quoted', (v) => (v as num).toInt()),
    reserved: $checkedConvert('reserved', (v) => (v as num).toInt()),
    booked: $checkedConvert('booked', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsDtoOutputJourneyToJson(
  AnalyticsDtoOutputJourney instance,
) => <String, dynamic>{
  'asked': instance.asked,
  'quoted': instance.quoted,
  'reserved': instance.reserved,
  'booked': instance.booked,
};
