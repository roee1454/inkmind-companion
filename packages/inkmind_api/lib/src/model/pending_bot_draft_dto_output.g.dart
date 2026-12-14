// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_bot_draft_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingBotDraftDtoOutput _$PendingBotDraftDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PendingBotDraftDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['draft']);
  final val = PendingBotDraftDtoOutput(
    draft: $checkedConvert(
      'draft',
      (v) => v == null
          ? null
          : PendingBotDraftDtoOutputDraft.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$PendingBotDraftDtoOutputToJson(
  PendingBotDraftDtoOutput instance,
) => <String, dynamic>{'draft': instance.draft?.toJson()};
