// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_list_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerListDtoOutput _$CustomerListDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerListDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = CustomerListDtoOutput(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CustomerListDtoOutputItemsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CustomerListDtoOutputToJson(
  CustomerListDtoOutput instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
