// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_impact_result_dto_output_blockers_inner_one_of_appointments_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner
_$DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const ['id', 'startTime', 'status', 'staffName'],
    );
    final val = DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner(
      id: $checkedConvert('id', (v) => v as String),
      startTime: $checkedConvert(
        'startTime',
        (v) => DateTime.parse(v as String),
      ),
      status: $checkedConvert('status', (v) => v as String),
      staffName: $checkedConvert('staffName', (v) => v as String?),
    );
    return val;
  },
);

Map<String, dynamic>
_$DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInnerToJson(
  DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'startTime': instance.startTime.toIso8601String(),
  'status': instance.status,
  'staffName': instance.staffName,
};
