// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_impact_result_dto_output_blockers_inner_one_of1.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteImpactResultDtoOutputBlockersInnerOneOf1
_$DeleteImpactResultDtoOutputBlockersInnerOneOf1FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DeleteImpactResultDtoOutputBlockersInnerOneOf1', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['code']);
  final val = DeleteImpactResultDtoOutputBlockersInnerOneOf1(
    code: $checkedConvert(
      'code',
      (v) => $enumDecode(
        _$DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnumEnumMap,
        v,
        unknownValue: DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnum
            .unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$DeleteImpactResultDtoOutputBlockersInnerOneOf1ToJson(
  DeleteImpactResultDtoOutputBlockersInnerOneOf1 instance,
) => <String, dynamic>{
  'code':
      _$DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnumEnumMap[instance
          .code]!,
};

const _$DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnumEnumMap = {
  DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnum.lastOwner:
      'last_owner',
  DeleteImpactResultDtoOutputBlockersInnerOneOf1CodeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
