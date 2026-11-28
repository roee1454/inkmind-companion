// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_actions_count_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingActionsCountDtoOutput _$PendingActionsCountDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PendingActionsCountDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count']);
  final val = PendingActionsCountDtoOutput(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$PendingActionsCountDtoOutputToJson(
  PendingActionsCountDtoOutput instance,
) => <String, dynamic>{'count': instance.count};
