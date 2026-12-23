// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_appointment_to_artist_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MoveAppointmentToArtistDto _$MoveAppointmentToArtistDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MoveAppointmentToArtistDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['staffId']);
  final val = MoveAppointmentToArtistDto(
    staffId: $checkedConvert('staffId', (v) => v as String),
    allowException: $checkedConvert('allowException', (v) => v as bool?),
    notifyCustomer: $checkedConvert('notifyCustomer', (v) => v as bool?),
    startTime: $checkedConvert(
      'startTime',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    moveProject: $checkedConvert('moveProject', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$MoveAppointmentToArtistDtoToJson(
  MoveAppointmentToArtistDto instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'allowException': ?instance.allowException,
  'notifyCustomer': ?instance.notifyCustomer,
  'startTime': ?instance.startTime?.toIso8601String(),
  'moveProject': ?instance.moveProject,
};
