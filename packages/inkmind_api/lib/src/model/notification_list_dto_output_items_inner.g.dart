// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_list_dto_output_items_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationListDtoOutputItemsInner
_$NotificationListDtoOutputItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationListDtoOutputItemsInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'title',
      'message',
      'type',
      'kind',
      'read',
      'link',
      'createdAt',
    ],
  );
  final val = NotificationListDtoOutputItemsInner(
    id: $checkedConvert('id', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    message: $checkedConvert('message', (v) => v as String),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$NotificationListDtoOutputItemsInnerTypeEnumEnumMap,
        v,
        unknownValue:
            NotificationListDtoOutputItemsInnerTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$NotificationListDtoOutputItemsInnerKindEnumEnumMap,
        v,
        unknownValue:
            NotificationListDtoOutputItemsInnerKindEnum.unknownDefaultOpenApi,
      ),
    ),
    read: $checkedConvert('read', (v) => v as bool),
    link: $checkedConvert('link', (v) => v as String?),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$NotificationListDtoOutputItemsInnerToJson(
  NotificationListDtoOutputItemsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'message': instance.message,
  'type': _$NotificationListDtoOutputItemsInnerTypeEnumEnumMap[instance.type]!,
  'kind': _$NotificationListDtoOutputItemsInnerKindEnumEnumMap[instance.kind]!,
  'read': instance.read,
  'link': instance.link,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$NotificationListDtoOutputItemsInnerTypeEnumEnumMap = {
  NotificationListDtoOutputItemsInnerTypeEnum.info: 'info',
  NotificationListDtoOutputItemsInnerTypeEnum.warning: 'warning',
  NotificationListDtoOutputItemsInnerTypeEnum.error: 'error',
  NotificationListDtoOutputItemsInnerTypeEnum.success: 'success',
  NotificationListDtoOutputItemsInnerTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$NotificationListDtoOutputItemsInnerKindEnumEnumMap = {
  NotificationListDtoOutputItemsInnerKindEnum.system: 'system',
  NotificationListDtoOutputItemsInnerKindEnum.whatsappMessage:
      'whatsapp_message',
  NotificationListDtoOutputItemsInnerKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
