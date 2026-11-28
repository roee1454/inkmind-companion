// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_staff_dto_work_hours_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateStaffDtoWorkHoursInner _$UpdateStaffDtoWorkHoursInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateStaffDtoWorkHoursInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['dayOfWeek', 'startTime', 'endTime']);
  final val = UpdateStaffDtoWorkHoursInner(
    dayOfWeek: $checkedConvert('dayOfWeek', (v) => (v as num).toInt()),
    startTime: $checkedConvert('startTime', (v) => v as String),
    endTime: $checkedConvert('endTime', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$UpdateStaffDtoWorkHoursInnerToJson(
  UpdateStaffDtoWorkHoursInner instance,
) => <String, dynamic>{
  'dayOfWeek': instance.dayOfWeek,
  'startTime': instance.startTime,
  'endTime': instance.endTime,
};
