// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_action_dto_output_diff_rows_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpActionDtoOutputDiffRowsInner _$McpActionDtoOutputDiffRowsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('McpActionDtoOutputDiffRowsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['label', 'before', 'after']);
  final val = McpActionDtoOutputDiffRowsInner(
    label: $checkedConvert('label', (v) => v as String),
    before: $checkedConvert('before', (v) => v as String),
    after: $checkedConvert('after', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$McpActionDtoOutputDiffRowsInnerToJson(
  McpActionDtoOutputDiffRowsInner instance,
) => <String, dynamic>{
  'label': instance.label,
  'before': instance.before,
  'after': instance.after,
};
