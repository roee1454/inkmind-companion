// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_moved_to_artist_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentMovedToArtistDtoOutput _$AppointmentMovedToArtistDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentMovedToArtistDtoOutput', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['appointment', 'projectMoved', 'customerTold'],
  );
  final val = AppointmentMovedToArtistDtoOutput(
    appointment: $checkedConvert(
      'appointment',
      (v) => AppointmentMovedToArtistDtoOutputAppointment.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
    projectMoved: $checkedConvert('projectMoved', (v) => v as bool),
    customerTold: $checkedConvert(
      'customerTold',
      (v) => $enumDecode(
        _$AppointmentMovedToArtistDtoOutputCustomerToldEnumEnumMap,
        v,
        unknownValue: AppointmentMovedToArtistDtoOutputCustomerToldEnum
            .unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$AppointmentMovedToArtistDtoOutputToJson(
  AppointmentMovedToArtistDtoOutput instance,
) => <String, dynamic>{
  'appointment': instance.appointment.toJson(),
  'projectMoved': instance.projectMoved,
  'customerTold':
      _$AppointmentMovedToArtistDtoOutputCustomerToldEnumEnumMap[instance
          .customerTold]!,
};

const _$AppointmentMovedToArtistDtoOutputCustomerToldEnumEnumMap = {
  AppointmentMovedToArtistDtoOutputCustomerToldEnum.sent: 'sent',
  AppointmentMovedToArtistDtoOutputCustomerToldEnum.notAsked: 'not_asked',
  AppointmentMovedToArtistDtoOutputCustomerToldEnum.windowClosed:
      'window_closed',
  AppointmentMovedToArtistDtoOutputCustomerToldEnum.noConversation:
      'no_conversation',
  AppointmentMovedToArtistDtoOutputCustomerToldEnum.blocked: 'blocked',
  AppointmentMovedToArtistDtoOutputCustomerToldEnum.failed: 'failed',
  AppointmentMovedToArtistDtoOutputCustomerToldEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
