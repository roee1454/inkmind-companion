// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mcp_action_dto_output_diff.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

McpActionDtoOutputDiff _$McpActionDtoOutputDiffFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('McpActionDtoOutputDiff', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['summary', 'rows']);
  final val = McpActionDtoOutputDiff(
    summary: $checkedConvert('summary', (v) => v as String),
    rows: $checkedConvert(
      'rows',
      (v) => (v as List<dynamic>)
          .map(
            (e) => McpActionDtoOutputDiffRowsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$McpActionDtoOutputDiffToJson(
  McpActionDtoOutputDiff instance,
) => <String, dynamic>{
  'summary': instance.summary,
  'rows': instance.rows.map((e) => e.toJson()).toList(),
};
