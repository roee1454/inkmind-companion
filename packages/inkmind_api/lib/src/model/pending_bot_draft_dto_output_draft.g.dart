// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_bot_draft_dto_output_draft.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingBotDraftDtoOutputDraft _$PendingBotDraftDtoOutputDraftFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PendingBotDraftDtoOutputDraft', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['turnId', 'text', 'createdAt']);
  final val = PendingBotDraftDtoOutputDraft(
    turnId: $checkedConvert('turnId', (v) => v as String),
    text: $checkedConvert('text', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$PendingBotDraftDtoOutputDraftToJson(
  PendingBotDraftDtoOutputDraft instance,
) => <String, dynamic>{
  'turnId': instance.turnId,
  'text': instance.text,
  'createdAt': instance.createdAt.toIso8601String(),
};
