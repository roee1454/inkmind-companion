// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_dto_output_items_value.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChecklistDtoOutputItemsValue _$ChecklistDtoOutputItemsValueFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ChecklistDtoOutputItemsValue', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['dismissed']);
  final val = ChecklistDtoOutputItemsValue(
    dismissed: $checkedConvert('dismissed', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ChecklistDtoOutputItemsValueToJson(
  ChecklistDtoOutputItemsValue instance,
) => <String, dynamic>{'dismissed': instance.dismissed};
