// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HolidayDtoOutput _$HolidayDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HolidayDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['title', 'date', 'hebrew']);
      final val = HolidayDtoOutput(
        title: $checkedConvert('title', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        hebrew: $checkedConvert('hebrew', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$HolidayDtoOutputToJson(HolidayDtoOutput instance) =>
    <String, dynamic>{
      'title': instance.title,
      'date': instance.date,
      'hebrew': instance.hebrew,
    };
