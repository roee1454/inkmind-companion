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
      'status',
      'state',
      'staffCallReason',
      'staffCallDetails',
      'lastMessageAt',
      'lastMessagePreview',
      'lastMessageSender',
      'windowExpiresAt',
      'unreadCount',
      'botTurnPhase',
      'control',
      'botLevelOverride',
    ],
  );
  final val = ConversationDtoOutput(
    id: $checkedConvert('id', (v) => v as String),
    customerId: $checkedConvert('customerId', (v) => v as String),
    customerName: $checkedConvert('customerName', (v) => v as String),
    customerPhone: $checkedConvert('customerPhone', (v) => v as String),
    customerSource: $checkedConvert('customerSource', (v) => v as String?),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$ConversationDtoOutputStatusEnumEnumMap,
        v,
        unknownValue: ConversationDtoOutputStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(
        _$ConversationDtoOutputStateEnumEnumMap,
        v,
        unknownValue: ConversationDtoOutputStateEnum.unknownDefaultOpenApi,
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
    botLevelOverride: $checkedConvert(
      'botLevelOverride',
      (v) => $enumDecodeNullable(
        _$ConversationDtoOutputBotLevelOverrideEnumEnumMap,
        v,
        unknownValue:
            ConversationDtoOutputBotLevelOverrideEnum.unknownDefaultOpenApi,
      ),
    ),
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
  'status': _$ConversationDtoOutputStatusEnumEnumMap[instance.status]!,
  'state': _$ConversationDtoOutputStateEnumEnumMap[instance.state]!,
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
  'botLevelOverride':
      _$ConversationDtoOutputBotLevelOverrideEnumEnumMap[instance
          .botLevelOverride],
};

const _$ConversationDtoOutputStatusEnumEnumMap = {
  ConversationDtoOutputStatusEnum.botActive: 'bot_active',
  ConversationDtoOutputStatusEnum.escalated: 'escalated',
  ConversationDtoOutputStatusEnum.staffHandling: 'staff_handling',
  ConversationDtoOutputStatusEnum.closed: 'closed',
  ConversationDtoOutputStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ConversationDtoOutputStateEnumEnumMap = {
  ConversationDtoOutputStateEnum.NEW: 'NEW',
  ConversationDtoOutputStateEnum.WANTS_TO_BOOK: 'WANTS_TO_BOOK',
  ConversationDtoOutputStateEnum.COLLECTING_INFO: 'COLLECTING_INFO',
  ConversationDtoOutputStateEnum.WAITLIST: 'WAITLIST',
  ConversationDtoOutputStateEnum.AWAIT_PRICE_OFFER: 'AWAIT_PRICE_OFFER',
  ConversationDtoOutputStateEnum.AWAIT_HEALTH_NOTICE: 'AWAIT_HEALTH_NOTICE',
  ConversationDtoOutputStateEnum.AWAIT_PAYMENT: 'AWAIT_PAYMENT',
  ConversationDtoOutputStateEnum.AWAIT_FINAL_CONFIRMATION:
      'AWAIT_FINAL_CONFIRMATION',
  ConversationDtoOutputStateEnum.AWAITING_APPOINTMENT: 'AWAITING_APPOINTMENT',
  ConversationDtoOutputStateEnum.PROJECT_IN_PROGRESS: 'PROJECT_IN_PROGRESS',
  ConversationDtoOutputStateEnum.AWAIT_NPS_SCORE: 'AWAIT_NPS_SCORE',
  ConversationDtoOutputStateEnum.COMPLETED: 'COMPLETED',
  ConversationDtoOutputStateEnum.unknownDefaultOpenApi:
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
