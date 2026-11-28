// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_block_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimeBlockDtoOutput _$TimeBlockDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TimeBlockDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'staffId',
      'startTime',
      'endTime',
      'reason',
      'createdById',
      'createdAt',
      'conflictingAppointments',
    ],
  );
  final val = TimeBlockDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    staffId: $checkedConvert('staffId', (v) => v as String),
    startTime: $checkedConvert('startTime', (v) => DateTime.parse(v as String)),
    endTime: $checkedConvert('endTime', (v) => DateTime.parse(v as String)),
    reason: $checkedConvert('reason', (v) => v as String?),
    createdById: $checkedConvert('createdById', (v) => v as String?),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    conflictingAppointments: $checkedConvert(
      'conflictingAppointments',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$TimeBlockDtoOutputToJson(TimeBlockDtoOutput instance) =>
    <String, dynamic>{
      'id': instance.id,
      'staffId': instance.staffId,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime.toIso8601String(),
      'reason': instance.reason,
      'createdById': instance.createdById,
      'createdAt': instance.createdAt.toIso8601String(),
      'conflictingAppointments': instance.conflictingAppointments,
    };
