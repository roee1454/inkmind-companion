// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moved_appointment_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovedAppointmentDtoOutput _$MovedAppointmentDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MovedAppointmentDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['projectId']);
  final val = MovedAppointmentDtoOutput(
    projectId: $checkedConvert('projectId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$MovedAppointmentDtoOutputToJson(
  MovedAppointmentDtoOutput instance,
) => <String, dynamic>{'projectId': instance.projectId};
