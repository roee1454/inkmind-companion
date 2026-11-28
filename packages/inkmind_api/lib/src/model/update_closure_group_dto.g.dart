// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_closure_group_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateClosureGroupDto _$UpdateClosureGroupDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateClosureGroupDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['ids', 'reason']);
  final val = UpdateClosureGroupDto(
    ids: $checkedConvert(
      'ids',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    reason: $checkedConvert('reason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$UpdateClosureGroupDtoToJson(
  UpdateClosureGroupDto instance,
) => <String, dynamic>{'ids': instance.ids, 'reason': instance.reason};
