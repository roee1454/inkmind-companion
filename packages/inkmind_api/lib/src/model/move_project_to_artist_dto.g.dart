// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_project_to_artist_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MoveProjectToArtistDto _$MoveProjectToArtistDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MoveProjectToArtistDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['staffId']);
  final val = MoveProjectToArtistDto(
    staffId: $checkedConvert('staffId', (v) => v as String),
    allowException: $checkedConvert('allowException', (v) => v as bool?),
    notifyCustomer: $checkedConvert('notifyCustomer', (v) => v as bool?),
    moveAppointments: $checkedConvert('moveAppointments', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$MoveProjectToArtistDtoToJson(
  MoveProjectToArtistDto instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'allowException': ?instance.allowException,
  'notifyCustomer': ?instance.notifyCustomer,
  'moveAppointments': ?instance.moveAppointments,
};
