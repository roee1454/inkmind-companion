// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteResultDtoOutput _$DeleteResultDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DeleteResultDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['status']);
  final val = DeleteResultDtoOutput(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$DeleteResultDtoOutputStatusEnumEnumMap,
        v,
        unknownValue: DeleteResultDtoOutputStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    label: $checkedConvert('label', (v) => v as String?),
    blocker: $checkedConvert(
      'blocker',
      (v) => v == null
          ? null
          : DeleteImpactResultDtoOutputBlockersInner.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
  );
  return val;
});

Map<String, dynamic> _$DeleteResultDtoOutputToJson(
  DeleteResultDtoOutput instance,
) => <String, dynamic>{
  'status': _$DeleteResultDtoOutputStatusEnumEnumMap[instance.status]!,
  'label': ?instance.label,
  'blocker': ?instance.blocker?.toJson(),
};

const _$DeleteResultDtoOutputStatusEnumEnumMap = {
  DeleteResultDtoOutputStatusEnum.deleted: 'deleted',
  DeleteResultDtoOutputStatusEnum.notFound: 'not_found',
  DeleteResultDtoOutputStatusEnum.forbidden: 'forbidden',
  DeleteResultDtoOutputStatusEnum.blocked: 'blocked',
  DeleteResultDtoOutputStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
