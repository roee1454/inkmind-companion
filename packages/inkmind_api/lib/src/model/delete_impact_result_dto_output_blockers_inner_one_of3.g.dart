// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_impact_result_dto_output_blockers_inner_one_of3.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteImpactResultDtoOutputBlockersInnerOneOf3
_$DeleteImpactResultDtoOutputBlockersInnerOneOf3FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DeleteImpactResultDtoOutputBlockersInnerOneOf3', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['code', 'collection', 'count']);
  final val = DeleteImpactResultDtoOutputBlockersInnerOneOf3(
    code: $checkedConvert(
      'code',
      (v) => $enumDecode(
        _$DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnumEnumMap,
        v,
        unknownValue: DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnum
            .unknownDefaultOpenApi,
      ),
    ),
    collection: $checkedConvert('collection', (v) => v as String),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$DeleteImpactResultDtoOutputBlockersInnerOneOf3ToJson(
  DeleteImpactResultDtoOutputBlockersInnerOneOf3 instance,
) => <String, dynamic>{
  'code':
      _$DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnumEnumMap[instance
          .code]!,
  'collection': instance.collection,
  'count': instance.count,
};

const _$DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnumEnumMap = {
  DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnum.restrictedRelation:
      'restricted_relation',
  DeleteImpactResultDtoOutputBlockersInnerOneOf3CodeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
