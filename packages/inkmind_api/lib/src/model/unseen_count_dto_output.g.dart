// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unseen_count_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UnseenCountDtoOutput _$UnseenCountDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UnseenCountDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count']);
  final val = UnseenCountDtoOutput(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$UnseenCountDtoOutputToJson(
  UnseenCountDtoOutput instance,
) => <String, dynamic>{'count': instance.count};
