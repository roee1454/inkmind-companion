// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passkey_list_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasskeyListDtoOutput _$PasskeyListDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PasskeyListDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = PasskeyListDtoOutput(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => PasskeyListDtoOutputItemsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$PasskeyListDtoOutputToJson(
  PasskeyListDtoOutput instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
