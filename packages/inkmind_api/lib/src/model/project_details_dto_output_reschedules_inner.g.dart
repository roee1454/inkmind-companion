// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_details_dto_output_reschedules_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProjectDetailsDtoOutputReschedulesInner
_$ProjectDetailsDtoOutputReschedulesInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProjectDetailsDtoOutputReschedulesInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'appointmentId',
          'fromStart',
          'toStart',
          'actor',
          'at',
        ],
      );
      final val = ProjectDetailsDtoOutputReschedulesInner(
        appointmentId: $checkedConvert('appointmentId', (v) => v as String),
        fromStart: $checkedConvert('fromStart', (v) => v as String),
        toStart: $checkedConvert('toStart', (v) => v as String),
        actor: $checkedConvert('actor', (v) => v as String),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$ProjectDetailsDtoOutputReschedulesInnerToJson(
  ProjectDetailsDtoOutputReschedulesInner instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'fromStart': instance.fromStart,
  'toStart': instance.toStart,
  'actor': instance.actor,
  'at': instance.at.toIso8601String(),
};
