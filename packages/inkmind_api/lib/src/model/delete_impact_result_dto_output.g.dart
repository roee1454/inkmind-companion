// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_impact_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteImpactResultDtoOutput _$DeleteImpactResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DeleteImpactResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['status']);
  final val = DeleteImpactResultDtoOutput(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$DeleteImpactResultDtoOutputStatusEnumEnumMap,
        v,
        unknownValue:
            DeleteImpactResultDtoOutputStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    label: $checkedConvert('label', (v) => v as String?),
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => DeleteImpactResultDtoOutputItemsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    blockers: $checkedConvert(
      'blockers',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => DeleteImpactResultDtoOutputBlockersInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$DeleteImpactResultDtoOutputToJson(
  DeleteImpactResultDtoOutput instance,
) => <String, dynamic>{
  'status': _$DeleteImpactResultDtoOutputStatusEnumEnumMap[instance.status]!,
  'label': ?instance.label,
  'items': ?instance.items?.map((e) => e.toJson()).toList(),
  'blockers': ?instance.blockers?.map((e) => e.toJson()).toList(),
};

const _$DeleteImpactResultDtoOutputStatusEnumEnumMap = {
  DeleteImpactResultDtoOutputStatusEnum.ok: 'ok',
  DeleteImpactResultDtoOutputStatusEnum.notFound: 'not_found',
  DeleteImpactResultDtoOutputStatusEnum.forbidden: 'forbidden',
  DeleteImpactResultDtoOutputStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
