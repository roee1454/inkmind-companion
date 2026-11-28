// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_staff_result_dto_output_staff_work_hours_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateStaffResultDtoOutputStaffWorkHoursInner
_$CreateStaffResultDtoOutputStaffWorkHoursInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateStaffResultDtoOutputStaffWorkHoursInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['dayOfWeek', 'startTime', 'endTime']);
  final val = CreateStaffResultDtoOutputStaffWorkHoursInner(
    dayOfWeek: $checkedConvert('dayOfWeek', (v) => (v as num).toInt()),
    startTime: $checkedConvert('startTime', (v) => v as String),
    endTime: $checkedConvert('endTime', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreateStaffResultDtoOutputStaffWorkHoursInnerToJson(
  CreateStaffResultDtoOutputStaffWorkHoursInner instance,
) => <String, dynamic>{
  'dayOfWeek': instance.dayOfWeek,
  'startTime': instance.startTime,
  'endTime': instance.endTime,
};
