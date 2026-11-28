// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_impact_result_dto_output_blockers_inner_one_of.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteImpactResultDtoOutputBlockersInnerOneOf
_$DeleteImpactResultDtoOutputBlockersInnerOneOfFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DeleteImpactResultDtoOutputBlockersInnerOneOf', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['code', 'appointments']);
  final val = DeleteImpactResultDtoOutputBlockersInnerOneOf(
    code: $checkedConvert(
      'code',
      (v) => $enumDecode(
        _$DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnumEnumMap,
        v,
        unknownValue: DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnum
            .unknownDefaultOpenApi,
      ),
    ),
    appointments: $checkedConvert(
      'appointments',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                DeleteImpactResultDtoOutputBlockersInnerOneOfAppointmentsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$DeleteImpactResultDtoOutputBlockersInnerOneOfToJson(
  DeleteImpactResultDtoOutputBlockersInnerOneOf instance,
) => <String, dynamic>{
  'code':
      _$DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnumEnumMap[instance
          .code]!,
  'appointments': instance.appointments.map((e) => e.toJson()).toList(),
};

const _$DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnumEnumMap = {
  DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnum.activeAppointments:
      'active_appointments',
  DeleteImpactResultDtoOutputBlockersInnerOneOfCodeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
