// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_selector_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSelectorDto _$NotificationSelectorDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationSelectorDto', json, ($checkedConvert) {
  final val = NotificationSelectorDto(
    ids: $checkedConvert(
      'ids',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
    ),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecodeNullable(
        _$NotificationSelectorDtoKindEnumEnumMap,
        v,
        unknownValue: NotificationSelectorDtoKindEnum.unknownDefaultOpenApi,
      ),
    ),
    all: $checkedConvert('all', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$NotificationSelectorDtoToJson(
  NotificationSelectorDto instance,
) => <String, dynamic>{
  'ids': ?instance.ids,
  'kind': ?_$NotificationSelectorDtoKindEnumEnumMap[instance.kind],
  'all': ?instance.all,
};

const _$NotificationSelectorDtoKindEnumEnumMap = {
  NotificationSelectorDtoKindEnum.system: 'system',
  NotificationSelectorDtoKindEnum.whatsappMessage: 'whatsapp_message',
  NotificationSelectorDtoKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
