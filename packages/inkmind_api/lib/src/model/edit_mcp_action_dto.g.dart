// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_mcp_action_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditMcpActionDto _$EditMcpActionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EditMcpActionDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['editing']);
      final val = EditMcpActionDto(
        editing: $checkedConvert('editing', (v) => v as bool),
        args: $checkedConvert(
          'args',
          (v) => (v as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as Object),
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EditMcpActionDtoToJson(EditMcpActionDto instance) =>
    <String, dynamic>{'editing': instance.editing, 'args': ?instance.args};
