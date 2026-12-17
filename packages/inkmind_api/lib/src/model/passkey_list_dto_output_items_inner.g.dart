// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_list_dto_output_items_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyListDtoOutputItemsInner _$PasskeyListDtoOutputItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasskeyListDtoOutputItemsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'deviceName',
      'backedUp',
      'createdAt',
      'lastUsedAt',
    ],
  );
  final val = PasskeyListDtoOutputItemsInner(
    id: $checkedConvert('id', (v) => v as String),
    deviceName: $checkedConvert('deviceName', (v) => v as String),
    backedUp: $checkedConvert('backedUp', (v) => v as bool),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    lastUsedAt: $checkedConvert(
      'lastUsedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$PasskeyListDtoOutputItemsInnerToJson(
  PasskeyListDtoOutputItemsInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'deviceName': instance.deviceName,
  'backedUp': instance.backedUp,
  'createdAt': instance.createdAt.toIso8601String(),
  'lastUsedAt': instance.lastUsedAt?.toIso8601String(),
};
