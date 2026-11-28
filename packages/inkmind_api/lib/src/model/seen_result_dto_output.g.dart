// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seen_result_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeenResultDtoOutput _$SeenResultDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SeenResultDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['readNotifications']);
      final val = SeenResultDtoOutput(
        readNotifications: $checkedConvert(
          'readNotifications',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SeenResultDtoOutputToJson(
  SeenResultDtoOutput instance,
) => <String, dynamic>{'readNotifications': instance.readNotifications};
