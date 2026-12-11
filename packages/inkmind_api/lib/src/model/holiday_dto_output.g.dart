// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayDtoOutput _$HolidayDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HolidayDtoOutput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'key',
          'title',
          'hebrew',
          'date',
          'days',
          'minor',
          'closed',
        ],
      );
      final val = HolidayDtoOutput(
        key: $checkedConvert('key', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        hebrew: $checkedConvert('hebrew', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        days: $checkedConvert('days', (v) => (v as num).toInt()),
        minor: $checkedConvert('minor', (v) => v as bool),
        closed: $checkedConvert('closed', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$HolidayDtoOutputToJson(HolidayDtoOutput instance) =>
    <String, dynamic>{
      'key': instance.key,
      'title': instance.title,
      'hebrew': instance.hebrew,
      'date': instance.date,
      'days': instance.days,
      'minor': instance.minor,
      'closed': instance.closed,
    };
