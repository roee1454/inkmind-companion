// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_closures_batch_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateClosuresBatchDto _$CreateClosuresBatchDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateClosuresBatchDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = CreateClosuresBatchDto(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CreateClosuresBatchDtoItemsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CreateClosuresBatchDtoToJson(
  CreateClosuresBatchDto instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
