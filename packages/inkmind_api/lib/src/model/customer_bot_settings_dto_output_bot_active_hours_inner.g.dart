// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_bot_settings_dto_output_bot_active_hours_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerBotSettingsDtoOutputBotActiveHoursInner
_$CustomerBotSettingsDtoOutputBotActiveHoursInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerBotSettingsDtoOutputBotActiveHoursInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['day', 'start', 'end']);
  final val = CustomerBotSettingsDtoOutputBotActiveHoursInner(
    day: $checkedConvert('day', (v) => (v as num).toInt()),
    start: $checkedConvert('start', (v) => v as String),
    end: $checkedConvert('end', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CustomerBotSettingsDtoOutputBotActiveHoursInnerToJson(
  CustomerBotSettingsDtoOutputBotActiveHoursInner instance,
) => <String, dynamic>{
  'day': instance.day,
  'start': instance.start,
  'end': instance.end,
};
