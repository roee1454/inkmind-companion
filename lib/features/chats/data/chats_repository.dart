import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../../../ui/ui.dart';
import 'chat_models.dart';

/// Everything the conversations feature asks the server. Screens never see the generated DTOs.
class ChatsRepository {
  ChatsRepository(this._api);
  final InkmindApi _api;

  ConversationsApi get _chats => _api.getConversationsApi();
  ConversationActionsApi get _actions => _api.getConversationActionsApi();

  Future<List<ChatSummary>> list() => guard(() async {
    final dtos = (await _chats.conversationsControllerList()).data!;
    return [for (final d in dtos) _summary(d)];
  });

  Future<int> unseenCount() => guard(() async => (await _chats.conversationsControllerUnseenCount()).data!.count);

  /// The newest messages first page; pass [before] (a message's timestamp) for older ones. Oldest first in the result.
  Future<MessagesPage> messages(String id, {int limit = 50, DateTime? before}) => guard(() async {
    final page = (await _chats.conversationsControllerMessages(id: id, limit: limit, before: before?.toUtc().toIso8601String())).data!;
    return MessagesPage(messages: [for (final m in page.messages) _message(m)]..sort((a, b) => a.timestamp.compareTo(b.timestamp)), hasMore: page.hasMore);
  });

  Future<void> markSeen(String id) => guard(() async => _chats.conversationsControllerSeen(id: id));

  Future<ChatMessage> send(String id, String body) => guard(
    () async => _messageOf((await _actions.conversationActionsControllerSend(id: id, sendMessageDto: SendMessageDto(body: body))).data!),
  );

  Future<void> takeOver(String id) => guard(() async => _actions.conversationActionsControllerTakeOver(id: id));

  /// Hands the conversation back to the bot. [instruction] is private guidance; [answerNow] makes it reply immediately.
  Future<void> resume(String id, {String? instruction, bool answerNow = true}) => guard(
    () async => _actions.conversationActionsControllerResume(
      id: id,
      resumeBotDto: ResumeBotDto(instruction: (instruction ?? '').trim().isEmpty ? null : instruction!.trim(), triggerTurn: answerNow),
    ),
  );

  Future<void> resetBot(String id) => guard(() async => _actions.conversationActionsControllerReset(id: id));

  Future<void> cancelBotTurn(String id) => guard(() async => _actions.conversationActionsControllerCancelBotTurn(id: id));

  /// The appointment this conversation is about, or null when there is none open.
  Future<AppointmentBrief?> activeAppointment(String id) => guard(() async {
    final s = (await _actions.conversationActionsControllerActiveAppointment(id: id)).data?.summary;
    if (s == null) return null;
    return AppointmentBrief(
      id: s.id,
      type: s.type.name,
      when: '${s.date} · ${s.timeSlot}',
      staffName: s.staffName,
      description: s.tattooDescription,
      priceMin: s.priceMinIls,
      priceMax: s.priceMaxIls,
      deposit: s.depositAmount,
      depositPaid: s.depositPaid,
      receiptUrl: s.paymentReceiptUrl,
      slotConfirmed: s.slotConfirmed,
      health: HealthDeclaration(
        signed: s.healthDeclarationSigned,
        signedAt: s.healthDeclarationDate,
        allergies: s.allergies,
        medicalNotes: s.medicalNotes,
        answers: {
          for (final e in (s.healthDeclarationAnswers ?? const <String, Object?>{}).entries) e.key: '${e.value}',
        },
      ),
    );
  });

  Future<void> confirmDeposit(String id) => guard(() async => _actions.conversationActionsControllerConfirmDeposit(id: id));

  Future<void> rejectReceipt(String id) => guard(() async => _actions.conversationActionsControllerRejectReceipt(id: id));

  Future<void> confirmCancellation(String id, {String? appointmentId}) => guard(
    () async => _actions.conversationActionsControllerConfirmCancellation(id: id, confirmCancellationDto: ConfirmCancellationDto(appointmentId: appointmentId)),
  );

  Future<void> confirmBooking(String id) => guard(() async => _actions.conversationActionsControllerConfirmBooking(id: id));

  Future<void> resendHealthDeclaration(String id) => guard(() async => _actions.conversationActionsControllerResendHealth(id: id));

  Future<void> confirmHealthDeclaration(String id) => guard(() async => _actions.conversationActionsControllerConfirmHealth(id: id));

  Future<void> setMediaCategory(String messageId, MediaCategory? category) => guard(
    () async => _actions.conversationActionsControllerSetMediaCategory(
      messageId: messageId,
      setMediaCategoryDto: SetMediaCategoryDto(category: category == null ? null : (category == MediaCategory.inspiration ? SetMediaCategoryDtoCategoryEnum.inspiration : SetMediaCategoryDtoCategoryEnum.verification)),
    ),
  );

  /// Sends a template to a customer whose 24-hour window closed.
  Future<ChatMessage> sendTemplate(String id, {required MessageTemplate template, required List<String> values}) => guard(
    () async => _messageOf((await _actions.conversationActionsControllerTemplate(
      id: id,
      sendTemplateDto: SendTemplateDto(
        templateName: template.name,
        languageCode: template.languageCode,
        parameters: values,
        renderedBody: template.render(values),
      ),
    )).data!),
  );

  Future<List<MessageTemplate>> templates() => guard(() async {
    final res = (await _api.getWhatsappApi().whatsAppStaffControllerList()).data!;
    return [
      for (final t in res.templates)
        if (t.status.toUpperCase() == 'APPROVED')
          MessageTemplate(
            name: t.name,
            displayName: t.displayName,
            bodyText: t.bodyText,
            languageCode: t.language,
            params: [for (final p in t.params) p.label],
          ),
    ];
  });

  /// Opens a conversation with a template, for a customer that has no open window. Returns the new conversation id.
  Future<String> startWithTemplate({required MessageTemplate template, required List<String> values, String? customerId, String? phone, String? customerName}) => guard(
    () async => (await _actions.conversationActionsControllerStartWithTemplate(
      startWithTemplateDto: StartWithTemplateDto(
        templateName: template.name,
        languageCode: template.languageCode,
        parameters: values,
        renderedBody: template.render(values),
        customerId: customerId,
        phone: phone,
        customerName: customerName,
        initialStatus: StartWithTemplateDtoInitialStatusEnum.staffHandling,
      ),
    )).data!.conversationId,
  );

  Future<void> sendPriceQuote(String appointmentId, {required int min, required int max, required int deposit, required int durationMinutes, int? sessions}) => guard(
    () async => _api.getAppointmentsApi().appointmentActionsControllerPriceQuote(
      id: appointmentId,
      sendPriceQuoteDto: SendPriceQuoteDto(priceMinIls: min, priceMaxIls: max, depositAmount: deposit, durationMinutes: durationMinutes, estimatedSessions: sessions),
    ),
  );

  Future<List<CustomerLite>> customers({String? query}) => guard(() async {
    final page = (await _api.getCustomersApi().customersControllerList(q: query, limit: 30)).data!;
    return [for (final c in page.items) CustomerLite(id: c.id, name: c.name ?? c.phone, phone: c.phone, chatId: c.chatId)];
  });

  Future<void> confirmSlot(String appointmentId) => guard(() async => _api.getAppointmentsApi().appointmentActionsControllerConfirmSlot(id: appointmentId));
}

ChatSummary _summary(ConversationDtoOutput d) => ChatSummary(
  id: d.id,
  customerId: d.customerId,
  customerName: d.customerName,
  customerPhone: d.customerPhone,
  status: switch (d.status.value) {
    'bot_active' => ChatStatus.botActive,
    'escalated' => ChatStatus.escalated,
    'staff_handling' => ChatStatus.staffHandling,
    _ => ChatStatus.closed,
  },
  state: _stateOf(d.state.value),
  staffCallReason: d.staffCallReason,
  staffCallDetails: d.staffCallDetails,
  lastMessageAt: d.lastMessageAt,
  lastMessagePreview: d.lastMessagePreview,
  lastMessageSender: _senderOf(d.lastMessageSender?.value),
  windowExpiresAt: d.windowExpiresAt,
  unreadCount: d.unreadCount,
  botTurnPhase: switch (d.botTurnPhase?.value) {
    'typing' => BotTurnPhase.typing,
    'cooldown' => BotTurnPhase.cooldown,
    _ => null,
  },
);

ChatState _stateOf(String s) => switch (s) {
  'WANTS_TO_BOOK' => ChatState.wantsToBook,
  'COLLECTING_INFO' => ChatState.collectingInfo,
  'WAITLIST' => ChatState.waitlist,
  'AWAIT_PRICE_OFFER' => ChatState.awaitPriceOffer,
  'AWAIT_HEALTH_NOTICE' => ChatState.awaitHealthNotice,
  'AWAIT_PAYMENT' => ChatState.awaitPayment,
  'AWAIT_FINAL_CONFIRMATION' => ChatState.awaitFinalConfirmation,
  'AWAITING_APPOINTMENT' => ChatState.awaitingAppointment,
  'PROJECT_IN_PROGRESS' => ChatState.projectInProgress,
  'AWAIT_NPS_SCORE' => ChatState.awaitNpsScore,
  'COMPLETED' => ChatState.completed,
  _ => ChatState.newLead,
};

MessageSender? _senderOf(String? s) => switch (s) {
  'customer' => MessageSender.client,
  'ai_bot' => MessageSender.bot,
  'staff' => MessageSender.staff,
  _ => null,
};

ChatMessage _message(MessagesPageDtoOutputMessagesInner m) => ChatMessage(
  id: m.id,
  sender: _senderOf(m.senderType.value) ?? MessageSender.client,
  body: m.body,
  timestamp: m.timestamp,
  type: m.type.value,
  mediaUrl: m.mediaUrl,
  status: _deliveryOf(m.status?.value),
  errorDetail: m.errorDetail,
  mediaCategory: _categoryOf(m.mediaCategory?.value),
  senderName: m.senderStaffName,
);

ChatMessage _messageOf(MessageDtoOutput m) => ChatMessage(
  id: m.id,
  sender: _senderOf(m.senderType.value) ?? MessageSender.staff,
  body: m.body,
  timestamp: m.timestamp,
  type: m.type.value,
  mediaUrl: m.mediaUrl,
  status: _deliveryOf(m.status?.value),
  errorDetail: m.errorDetail,
  mediaCategory: _categoryOf(m.mediaCategory?.value),
  senderName: m.senderStaffName,
);

DeliveryStatus? _deliveryOf(String? s) => switch (s) {
  'sent' => DeliveryStatus.sent,
  'delivered' => DeliveryStatus.delivered,
  'read' => DeliveryStatus.read,
  'failed' => DeliveryStatus.failed,
  _ => null,
};

MediaCategory? _categoryOf(String? s) => switch (s) {
  'inspiration' => MediaCategory.inspiration,
  'verification' => MediaCategory.verification,
  _ => null,
};

final chatsRepositoryProvider = Provider<ChatsRepository>((ref) => ChatsRepository(ref.watch(apiClientProvider).api));
