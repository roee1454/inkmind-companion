// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_customer_bot_settings_dto_bot_active_hours_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateCustomerBotSettingsDtoBotActiveHoursInner
_$UpdateCustomerBotSettingsDtoBotActiveHoursInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateCustomerBotSettingsDtoBotActiveHoursInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['day', 'start', 'end']);
  final val = UpdateCustomerBotSettingsDtoBotActiveHoursInner(
    day: $checkedConvert('day', (v) => (v as num).toInt()),
    start: $checkedConvert('start', (v) => v as String),
    end: $checkedConvert('end', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$UpdateCustomerBotSettingsDtoBotActiveHoursInnerToJson(
  UpdateCustomerBotSettingsDtoBotActiveHoursInner instance,
) => <String, dynamic>{
  'day': instance.day,
  'start': instance.start,
  'end': instance.end,
};
