// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChecklistDtoOutput _$ChecklistDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChecklistDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'cardDismissed']);
      final val = ChecklistDtoOutput(
        items: $checkedConvert(
          'items',
          (v) => (v as Map<String, dynamic>).map(
            (k, e) => MapEntry(
              k,
              ChecklistDtoOutputItemsValue.fromJson(e as Map<String, dynamic>),
            ),
          ),
        ),
        cardDismissed: $checkedConvert('cardDismissed', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ChecklistDtoOutputToJson(ChecklistDtoOutput instance) =>
    <String, dynamic>{
      'items': instance.items.map((k, e) => MapEntry(k, e.toJson())),
      'cardDismissed': instance.cardDismissed,
    };
