// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unread_count_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UnreadCountDtoOutput _$UnreadCountDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UnreadCountDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count']);
  final val = UnreadCountDtoOutput(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$UnreadCountDtoOutputToJson(
  UnreadCountDtoOutput instance,
) => <String, dynamic>{'count': instance.count};
