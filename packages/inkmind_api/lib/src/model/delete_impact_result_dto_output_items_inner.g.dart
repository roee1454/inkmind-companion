// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_impact_result_dto_output_items_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteImpactResultDtoOutputItemsInner
_$DeleteImpactResultDtoOutputItemsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeleteImpactResultDtoOutputItemsInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['collection', 'policy', 'count']);
      final val = DeleteImpactResultDtoOutputItemsInner(
        collection: $checkedConvert('collection', (v) => v as String),
        policy: $checkedConvert(
          'policy',
          (v) => $enumDecode(
            _$DeleteImpactResultDtoOutputItemsInnerPolicyEnumEnumMap,
            v,
            unknownValue: DeleteImpactResultDtoOutputItemsInnerPolicyEnum
                .unknownDefaultOpenApi,
          ),
        ),
        count: $checkedConvert('count', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$DeleteImpactResultDtoOutputItemsInnerToJson(
  DeleteImpactResultDtoOutputItemsInner instance,
) => <String, dynamic>{
  'collection': instance.collection,
  'policy':
      _$DeleteImpactResultDtoOutputItemsInnerPolicyEnumEnumMap[instance
          .policy]!,
  'count': instance.count,
};

const _$DeleteImpactResultDtoOutputItemsInnerPolicyEnumEnumMap = {
  DeleteImpactResultDtoOutputItemsInnerPolicyEnum.cascade: 'cascade',
  DeleteImpactResultDtoOutputItemsInnerPolicyEnum.nullify: 'nullify',
  DeleteImpactResultDtoOutputItemsInnerPolicyEnum.restrict: 'restrict',
  DeleteImpactResultDtoOutputItemsInnerPolicyEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
