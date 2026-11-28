// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_dto_output_project_position.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentDtoOutputProjectPosition
_$AppointmentDtoOutputProjectPositionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppointmentDtoOutputProjectPosition', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'sessionNumber',
          'sessionCount',
          'hasConsultation',
          'appointmentCount',
        ],
      );
      final val = AppointmentDtoOutputProjectPosition(
        sessionNumber: $checkedConvert(
          'sessionNumber',
          (v) => (v as num?)?.toInt(),
        ),
        sessionCount: $checkedConvert(
          'sessionCount',
          (v) => (v as num).toInt(),
        ),
        hasConsultation: $checkedConvert('hasConsultation', (v) => v as bool),
        appointmentCount: $checkedConvert(
          'appointmentCount',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AppointmentDtoOutputProjectPositionToJson(
  AppointmentDtoOutputProjectPosition instance,
) => <String, dynamic>{
  'sessionNumber': instance.sessionNumber,
  'sessionCount': instance.sessionCount,
  'hasConsultation': instance.hasConsultation,
  'appointmentCount': instance.appointmentCount,
};
