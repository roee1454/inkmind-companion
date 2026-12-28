// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationDtoOutput _$ConversationDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConversationDtoOutput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'customerId',
      'customerName',
      'customerPhone',
      'customerSource',
      'customerBlacklisted',
      'status',
      'staffCallReason',
      'staffCallDetails',
      'lastMessageAt',
      'lastMessagePreview',
      'lastMessageSender',
      'windowExpiresAt',
      'unreadCount',
      'botTurnPhase',
      'control',
      'pausedUntil',
      'botLevelOverride',
      'language',
      'draftWaiting',
      'openParkedQuestions',
      'archivedAt',
      'markedUnread',
      'pinnedBy',
      'mutedBy',
      'pastChatId',
    ],
  );
  final val = ConversationDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    customerId: $checkedConvert('customerId', (v) => v as String),
    customerName: $checkedConvert('customerName', (v) => v as String),
    customerPhone: $checkedConvert('customerPhone', (v) => v as String),
    customerSource: $checkedConvert('customerSource', (v) => v as String?),
    customerBlacklisted: $checkedConvert(
      'customerBlacklisted',
      (v) => v as bool,
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$ConversationDtoOutputStatusEnumEnumMap,
        v,
        unknownValue: ConversationDtoOutputStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    staffCallReason: $checkedConvert('staffCallReason', (v) => v as String?),
    staffCallDetails: $checkedConvert('staffCallDetails', (v) => v as String?),
    lastMessageAt: $checkedConvert(
      'lastMessageAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lastMessagePreview: $checkedConvert(
      'lastMessagePreview',
      (v) => v as String,
    ),
    lastMessageSender: $checkedConvert(
      'lastMessageSender',
      (v) => $enumDecodeNullable(
        _$ConversationDtoOutputLastMessageSenderEnumEnumMap,
        v,
        unknownValue:
            ConversationDtoOutputLastMessageSenderEnum.unknownDefaultOpenApi,
      ),
    ),
    windowExpiresAt: $checkedConvert(
      'windowExpiresAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    unreadCount: $checkedConvert('unreadCount', (v) => (v as num).toInt()),
    botTurnPhase: $checkedConvert(
      'botTurnPhase',
      (v) => $enumDecodeNullable(
        _$ConversationDtoOutputBotTurnPhaseEnumEnumMap,
        v,
        unknownValue:
            ConversationDtoOutputBotTurnPhaseEnum.unknownDefaultOpenApi,
      ),
    ),
    control: $checkedConvert(
      'control',
      (v) => $enumDecode(
        _$ConversationDtoOutputControlEnumEnumMap,
        v,
        unknownValue: ConversationDtoOutputControlEnum.unknownDefaultOpenApi,
      ),
    ),
    pausedUntil: $checkedConvert(
      'pausedUntil',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    botLevelOverride: $checkedConvert(
      'botLevelOverride',
      (v) => $enumDecodeNullable(
        _$ConversationDtoOutputBotLevelOverrideEnumEnumMap,
        v,
        unknownValue:
            ConversationDtoOutputBotLevelOverrideEnum.unknownDefaultOpenApi,
      ),
    ),
    language: $checkedConvert(
      'language',
      (v) => $enumDecode(
        _$ConversationDtoOutputLanguageEnumEnumMap,
        v,
        unknownValue: ConversationDtoOutputLanguageEnum.unknownDefaultOpenApi,
      ),
    ),
    draftWaiting: $checkedConvert('draftWaiting', (v) => v as bool),
    openParkedQuestions: $checkedConvert(
      'openParkedQuestions',
      (v) => (v as num).toInt(),
    ),
    archivedAt: $checkedConvert(
      'archivedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    markedUnread: $checkedConvert('markedUnread', (v) => v as bool),
    pinnedBy: $checkedConvert(
      'pinnedBy',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    mutedBy: $checkedConvert(
      'mutedBy',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    pastChatId: $checkedConvert('pastChatId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ConversationDtoOutputToJson(
  ConversationDtoOutput instance,
) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'customerPhone': instance.customerPhone,
  'customerSource': instance.customerSource,
  'customerBlacklisted': instance.customerBlacklisted,
  'status': _$ConversationDtoOutputStatusEnumEnumMap[instance.status]!,
  'staffCallReason': instance.staffCallReason,
  'staffCallDetails': instance.staffCallDetails,
  'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
  'lastMessagePreview': instance.lastMessagePreview,
  'lastMessageSender':
      _$ConversationDtoOutputLastMessageSenderEnumEnumMap[instance
          .lastMessageSender],
  'windowExpiresAt': instance.windowExpiresAt?.toIso8601String(),
  'unreadCount': instance.unreadCount,
  'botTurnPhase':
      _$ConversationDtoOutputBotTurnPhaseEnumEnumMap[instance.botTurnPhase],
  'control': _$ConversationDtoOutputControlEnumEnumMap[instance.control]!,
  'pausedUntil': instance.pausedUntil?.toIso8601String(),
  'botLevelOverride':
      _$ConversationDtoOutputBotLevelOverrideEnumEnumMap[instance
          .botLevelOverride],
  'language': _$ConversationDtoOutputLanguageEnumEnumMap[instance.language]!,
  'draftWaiting': instance.draftWaiting,
  'openParkedQuestions': instance.openParkedQuestions,
  'archivedAt': instance.archivedAt?.toIso8601String(),
  'markedUnread': instance.markedUnread,
  'pinnedBy': instance.pinnedBy,
  'mutedBy': instance.mutedBy,
  'pastChatId': instance.pastChatId,
};

const _$ConversationDtoOutputStatusEnumEnumMap = {
  ConversationDtoOutputStatusEnum.botActive: 'bot_active',
  ConversationDtoOutputStatusEnum.escalated: 'escalated',
  ConversationDtoOutputStatusEnum.staffHandling: 'staff_handling',
  ConversationDtoOutputStatusEnum.closed: 'closed',
  ConversationDtoOutputStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ConversationDtoOutputLastMessageSenderEnumEnumMap = {
  ConversationDtoOutputLastMessageSenderEnum.customer: 'customer',
  ConversationDtoOutputLastMessageSenderEnum.aiBot: 'ai_bot',
  ConversationDtoOutputLastMessageSenderEnum.staff: 'staff',
  ConversationDtoOutputLastMessageSenderEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ConversationDtoOutputBotTurnPhaseEnumEnumMap = {
  ConversationDtoOutputBotTurnPhaseEnum.cooldown: 'cooldown',
  ConversationDtoOutputBotTurnPhaseEnum.typing: 'typing',
  ConversationDtoOutputBotTurnPhaseEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ConversationDtoOutputControlEnumEnumMap = {
  ConversationDtoOutputControlEnum.bot: 'bot',
  ConversationDtoOutputControlEnum.staff: 'staff',
  ConversationDtoOutputControlEnum.paused: 'paused',
  ConversationDtoOutputControlEnum.blocked: 'blocked',
  ConversationDtoOutputControlEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ConversationDtoOutputBotLevelOverrideEnumEnumMap = {
  ConversationDtoOutputBotLevelOverrideEnum.off: 'off',
  ConversationDtoOutputBotLevelOverrideEnum.supervised: 'supervised',
  ConversationDtoOutputBotLevelOverrideEnum.free: 'free',
  ConversationDtoOutputBotLevelOverrideEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ConversationDtoOutputLanguageEnumEnumMap = {
  ConversationDtoOutputLanguageEnum.he: 'he',
  ConversationDtoOutputLanguageEnum.en: 'en',
  ConversationDtoOutputLanguageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
