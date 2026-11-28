// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_impact_result_dto_output_blockers_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteImpactResultDtoOutputBlockersInner
_$DeleteImpactResultDtoOutputBlockersInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DeleteImpactResultDtoOutputBlockersInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['code', 'appointments', 'collection', 'count'],
  );
  final val = DeleteImpactResultDtoOutputBlockersInner(
    code: $checkedConvert(
      'code',
      (v) => $enumDecode(
        _$DeleteImpactResultDtoOutputBlockersInnerCodeEnumEnumMap,
        v,
        unknownValue: DeleteImpactResultDtoOutputBlockersInnerCodeEnum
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
    collection: $checkedConvert('collection', (v) => v as String),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$DeleteImpactResultDtoOutputBlockersInnerToJson(
  DeleteImpactResultDtoOutputBlockersInner instance,
) => <String, dynamic>{
  'code':
      _$DeleteImpactResultDtoOutputBlockersInnerCodeEnumEnumMap[instance.code]!,
  'appointments': instance.appointments.map((e) => e.toJson()).toList(),
  'collection': instance.collection,
  'count': instance.count,
};

const _$DeleteImpactResultDtoOutputBlockersInnerCodeEnumEnumMap = {
  DeleteImpactResultDtoOutputBlockersInnerCodeEnum.restrictedRelation:
      'restricted_relation',
  DeleteImpactResultDtoOutputBlockersInnerCodeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
