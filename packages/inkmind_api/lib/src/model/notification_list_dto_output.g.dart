// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_list_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationListDtoOutput _$NotificationListDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationListDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = NotificationListDtoOutput(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => NotificationListDtoOutputItemsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$NotificationListDtoOutputToJson(
  NotificationListDtoOutput instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
