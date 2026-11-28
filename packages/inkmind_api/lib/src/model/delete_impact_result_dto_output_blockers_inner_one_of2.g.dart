// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_impact_result_dto_output_blockers_inner_one_of2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteImpactResultDtoOutputBlockersInnerOneOf2
_$DeleteImpactResultDtoOutputBlockersInnerOneOf2FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DeleteImpactResultDtoOutputBlockersInnerOneOf2', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['code']);
  final val = DeleteImpactResultDtoOutputBlockersInnerOneOf2(
    code: $checkedConvert(
      'code',
      (v) => $enumDecode(
        _$DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnumEnumMap,
        v,
        unknownValue: DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnum
            .unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$DeleteImpactResultDtoOutputBlockersInnerOneOf2ToJson(
  DeleteImpactResultDtoOutputBlockersInnerOneOf2 instance,
) => <String, dynamic>{
  'code':
      _$DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnumEnumMap[instance
          .code]!,
};

const _$DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnumEnumMap = {
  DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnum.selfDelete:
      'self_delete',
  DeleteImpactResultDtoOutputBlockersInnerOneOf2CodeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
