// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_moved_to_artist_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectMovedToArtistDtoOutput _$ProjectMovedToArtistDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProjectMovedToArtistDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['project', 'movedAppointmentIds', 'customerTold'],
  );
  final val = ProjectMovedToArtistDtoOutput(
    project: $checkedConvert(
      'project',
      (v) => ProjectMovedToArtistDtoOutputProject.fromJson(
        v as Map<String, dynamic>,
      ),
    ),
    movedAppointmentIds: $checkedConvert(
      'movedAppointmentIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    customerTold: $checkedConvert(
      'customerTold',
      (v) => $enumDecode(
        _$ProjectMovedToArtistDtoOutputCustomerToldEnumEnumMap,
        v,
        unknownValue:
            ProjectMovedToArtistDtoOutputCustomerToldEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProjectMovedToArtistDtoOutputToJson(
  ProjectMovedToArtistDtoOutput instance,
) => <String, dynamic>{
  'project': instance.project.toJson(),
  'movedAppointmentIds': instance.movedAppointmentIds,
  'customerTold':
      _$ProjectMovedToArtistDtoOutputCustomerToldEnumEnumMap[instance
          .customerTold]!,
};

const _$ProjectMovedToArtistDtoOutputCustomerToldEnumEnumMap = {
  ProjectMovedToArtistDtoOutputCustomerToldEnum.sent: 'sent',
  ProjectMovedToArtistDtoOutputCustomerToldEnum.notAsked: 'not_asked',
  ProjectMovedToArtistDtoOutputCustomerToldEnum.windowClosed: 'window_closed',
  ProjectMovedToArtistDtoOutputCustomerToldEnum.noConversation:
      'no_conversation',
  ProjectMovedToArtistDtoOutputCustomerToldEnum.blocked: 'blocked',
  ProjectMovedToArtistDtoOutputCustomerToldEnum.failed: 'failed',
  ProjectMovedToArtistDtoOutputCustomerToldEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
