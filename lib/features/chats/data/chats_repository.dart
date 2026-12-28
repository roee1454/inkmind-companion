import 'package:dio/dio.dart' show DioMediaType, MultipartFile;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../../../ui/ui.dart';
import '../../settings/data/customer_bot_models.dart' show BotLevel;
import '../../settings/data/settings_models.dart' show fromWire;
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

  Future<int> unseenCount() => guard(
    () async => (await _chats.conversationsControllerUnseenCount()).data!.count,
  );

  /// The newest messages first page; pass [before] (a message's id) for the ones before it. Oldest first in the result.
  Future<MessagesPage> messages(
    String id, {
    int limit = 50,
    String? before,
  }) => guard(() async {
    final page = (await _chats.conversationsControllerMessages(
      id: id,
      limit: limit,
      before: before,
    )).data!;
    return MessagesPage(
      messages: [for (final m in page.messages) _message(m)]
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp)),
      hasMore: page.hasMore,
    );
  });

  Future<void> markSeen(String id) =>
      guard(() async => _chats.conversationsControllerSeen(id: id));

  /// Changes how the conversation stands in the inbox and answers with its row. [unread] and [archived] are the whole
  /// studio's; [pinned] and [muted] are the signed-in member's own.
  Future<ChatSummary> mark(String id, {bool? unread, bool? archived, bool? pinned, bool? muted}) => guard(() async {
    final r = await _api.dio.patch<Object?>(
      '/v1/conversations/$id/marks',
      data: {'unread': ?unread, 'archived': ?archived, 'pinned': ?pinned, 'muted': ?muted},
    );
    return chatSummaryFromJson((r.data! as Map).cast<String, dynamic>());
  });

  /// Puts [emoji] on a message, where the customer sees it; null takes the studio's emoji off.
  Future<ChatMessage> react(String messageId, String? emoji) => guard(() async {
    final r = await _api.dio.put<Object?>('/v1/conversations/messages/$messageId/reaction', data: {'emoji': emoji});
    return chatMessageFromJson((r.data! as Map).cast<String, dynamic>());
  });

  /// [clientId] makes the send safe to repeat: the server answers a second one with the message it already sent.
  /// [replyToWamid] is the message it answers, which the customer sees quoted above it.
  Future<ChatMessage> send(String id, String body, {String? clientId, String? replyToWamid}) => guard(
    () async => _messageOf(
      (await _actions.conversationActionsControllerSend(
        id: id,
        sendMessageDto: SendMessageDto(body: body, clientId: clientId, replyToWamid: replyToWamid),
      )).data!,
    ),
  );

  /// Sends a file (BC-069). The server decides from its bytes whether it goes as a picture, a video or a file.
  /// [onProgress] gets 0 to 1 while it uploads; [clientId] makes the send safe to repeat, as for a text.
  Future<ChatMessage> sendAttachment(
    String id,
    PickedAttachment file, {
    String caption = '',
    String? clientId,
    String? replyToWamid,
    void Function(double progress)? onProgress,
  }) => guard(() async {
    // A plain call: the generated client builds no body for a multipart route.
    final r = await _api.dio.post<Object?>(
      '/v1/conversations/$id/attachments',
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(file.bytes, filename: file.name, contentType: DioMediaType.parse(file.mime)),
        'filename': file.name,
        if (caption.trim().isNotEmpty) 'caption': caption.trim(),
        'clientId': ?clientId,
        'replyToWamid': ?replyToWamid,
      }),
      onSendProgress: onProgress == null
          ? null
          : (sent, total) {
              if (total > 0) onProgress(sent / total);
            },
    );
    return chatMessageFromJson((r.data! as Map).cast<String, dynamic>());
  });

  /// Sends a recording as a WhatsApp voice note; the server converts it, so any format the phone records will do.
  Future<ChatMessage> sendVoice(String id, VoiceClip clip, {String? clientId, String? replyToWamid}) => guard(() async {
    // A plain call: the generated client builds no body for a multipart route (the server answered "Boundary not found").
    final r = await _api.dio.post<Object?>(
      '/v1/conversations/$id/voice-notes',
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(
          clip.audio.bytes,
          filename: clip.audio.filename,
          contentType: DioMediaType.parse(clip.audio.mimeType),
        ),
        'clientId': ?clientId,
        'replyToWamid': ?replyToWamid,
      }),
    );
    return chatMessageFromJson((r.data! as Map).cast<String, dynamic>());
  });

  Future<void> takeOver(String id) =>
      guard(() async => _actions.conversationActionsControllerTakeOver(id: id));

  /// Hands the conversation back to the bot (also ends a pause); [answerNow] makes it answer what the customer left.
  Future<void> resume(String id, {bool answerNow = true}) => guard(
    () async => _actions.conversationActionsControllerResume(
      id: id,
      resumeBotDto: ResumeBotDto(triggerTurn: answerNow),
    ),
  );

  /// The bot and its reminders stay silent until [until]; then it answers what the customer wrote meanwhile.
  Future<void> pause(String id, DateTime until) => guard(
    () async => _actions.conversationActionsControllerPause(
      id: id,
      pauseBotDto: PauseBotDto(until: until.toUtc()),
    ),
  );

  /// The customer's messages are kept, never answered, and nobody is notified, until [unblock].
  Future<void> block(String id) =>
      guard(() async => _actions.conversationActionsControllerBlock(id: id));

  Future<void> unblock(String id) =>
      guard(() async => _actions.conversationActionsControllerUnblock(id: id));

  Future<void> cancelBotTurn(String id) => guard(
    () async => _actions.conversationActionsControllerCancelBotTurn(id: id),
  );

  // ── the new bot engine: drafts and the level of one conversation ──

  /// The reply waiting for staff at the supervised level, or null.
  Future<BotDraft?> botDraft(String id) => guard(() async {
    final d = (await _actions.botDraftControllerPending(id: id)).data!.draft;
    return d == null
        ? null
        : BotDraft(turnId: d.turnId, text: d.text, createdAt: d.createdAt);
  });

  /// Sends the draft as written, or as [text] when staff edited it. Fails with `bot_draft_not_pending` (409) when it was
  /// already sent or dropped.
  Future<ChatMessage> sendBotDraft(String id, String turnId, {String? text}) =>
      guard(
        () async => _messageOf(
          (await _actions.botDraftControllerSend(
            id: id,
            turnId: turnId,
            sendBotDraftDto: SendBotDraftDto(text: text),
          )).data!,
        ),
      );

  Future<void> discardBotDraft(String id, String turnId) => guard(
    () async => _actions.botDraftControllerDiscard(id: id, turnId: turnId),
  );

  /// Sets how free the bot is in one conversation; null follows the studio. A plain call: the generated client leaves out
  /// a null, and null is the value that clears the choice.
  Future<BotLevel?> setBotLevel(String id, BotLevel? level) => guard(() async {
    final r = await _api.dio.put<Object?>(
      '/v1/conversations/$id/bot-level',
      data: {'level': level?.wire},
    );
    final raw = (r.data as Map?)?['level'] as String?;
    return fromWire(BotLevel.values, raw);
  });

  /// Sets the language the bot writes to this customer in.
  Future<ChatLanguage> setLanguage(String id, ChatLanguage language) =>
      guard(() async {
        final r = await _api.dio.put<Object?>(
          '/v1/conversations/$id/language',
          data: {'language': language.wire},
        );
        final raw = (r.data as Map?)?['language'] as String?;
        return raw == 'en' ? ChatLanguage.en : ChatLanguage.he;
      });

  Future<void> setMediaCategory(String messageId, MediaCategory? category) =>
      guard(
        () async => _actions.conversationActionsControllerSetMediaCategory(
          messageId: messageId,
          setMediaCategoryDto: SetMediaCategoryDto(
            category: category == null
                ? null
                : (category == MediaCategory.inspiration
                      ? SetMediaCategoryDtoCategoryEnum.inspiration
                      : SetMediaCategoryDtoCategoryEnum.verification),
          ),
        ),
      );

  /// Sends a template to a customer whose 24-hour window closed.
  Future<ChatMessage> sendTemplate(
    String id, {
    required MessageTemplate template,
    required List<String> values,
  }) => guard(
    () async => _messageOf(
      (await _actions.conversationActionsControllerTemplate(
        id: id,
        sendTemplateDto: SendTemplateDto(
          templateName: template.name,
          languageCode: template.languageCode,
          parameters: values,
          renderedBody: template.render(values),
        ),
      )).data!,
    ),
  );

  /// The approved templates, one per name: in the conversation's language when Meta approved it in that one, otherwise
  /// in Hebrew. Their names and descriptions come from the server's one template catalog, the same the bot settings show.
  Future<List<MessageTemplate>> templates({
    ChatLanguage language = ChatLanguage.he,
  }) => guard(() async {
    final res =
        (await _api.getWhatsappApi().whatsAppStaffControllerList()).data!;
    final byName = <String, MessageTemplate>{};
    for (final t in res.templates) {
      if (t.status.toUpperCase() != 'APPROVED') continue;
      final picked = MessageTemplate(
        name: t.name,
        displayName: t.displayName,
        description: t.description,
        bodyText: t.bodyText,
        languageCode: t.language,
        params: [for (final p in t.params) p.label],
      );
      // A wording of the studio's own has its own name on Meta; `key` is the template it stands for.
      final have = byName[t.key];
      final wanted = t.language.startsWith(language.wire);
      if (have == null || (wanted && !have.languageCode.startsWith(language.wire))) {
        byName[t.key] = picked;
      }
    }
    return byName.values.toList();
  });

  /// Opens a conversation with a template, for a customer that has no open window. Returns the new conversation id.
  Future<String> startWithTemplate({
    required MessageTemplate template,
    required List<String> values,
    String? customerId,
    String? phone,
    String? customerName,
  }) => guard(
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

  Future<List<CustomerLite>> customers({String? query}) => guard(() async {
    final page = (await _api.getCustomersApi().customersControllerList(
      q: query,
      limit: 30,
    )).data!;
    return [
      for (final c in page.items)
        CustomerLite(
          id: c.id,
          name: c.name ?? c.phone,
          phone: c.phone,
          chatId: c.chatId,
        ),
    ];
  });
}

/// An inbox row the live stream sent whole (the same JSON as the conversations route).
ChatSummary chatSummaryFromJson(Map<String, dynamic> json) => _summary(ConversationDtoOutput.fromJson(json));

/// A message the live stream sent whole (the same JSON as the send route answers).
ChatMessage chatMessageFromJson(Map<String, dynamic> json) => _messageOf(MessageDtoOutput.fromJson(json));

/// A message a send route answered with, for another feature's repository (the answer to a parked question).
ChatMessage chatMessageOf(MessageDtoOutput m) => _messageOf(m);

ChatSummary _summary(ConversationDtoOutput d) => ChatSummary(
  id: d.id,
  customerId: d.customerId,
  customerName: d.customerName,
  customerPhone: d.customerPhone,
  customerBlacklisted: d.customerBlacklisted,
  status: switch (d.status.value) {
    'bot_active' => ChatStatus.botActive,
    'escalated' => ChatStatus.escalated,
    'staff_handling' => ChatStatus.staffHandling,
    _ => ChatStatus.closed,
  },
  control: switch (d.control.value) {
    'staff' => ChatControl.staff,
    'paused' => ChatControl.paused,
    'blocked' => ChatControl.blocked,
    _ => ChatControl.bot,
  },
  pausedUntil: d.pausedUntil,
  draftWaiting: d.draftWaiting,
  openParkedQuestions: d.openParkedQuestions,
  archivedAt: d.archivedAt,
  markedUnread: d.markedUnread,
  pinnedBy: d.pinnedBy,
  mutedBy: d.mutedBy,
  pastChatId: d.pastChatId,
  staffCallReason: d.staffCallReason,
  staffCallDetails: d.staffCallDetails,
  botLevelOverride: fromWire(BotLevel.values, d.botLevelOverride?.value),
  language: d.language.value == 'en' ? ChatLanguage.en : ChatLanguage.he,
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
  media: m.mediaUrl == null
      ? null
      : MessageMedia(
          url: m.mediaUrl!,
          downloadUrl: m.mediaDownloadUrl,
          mime: m.mediaMime,
          name: m.mediaName,
          bytes: m.mediaBytes,
          width: m.mediaWidth,
          height: m.mediaHeight,
        ),
  status: _deliveryOf(m.status?.value),
  errorDetail: m.errorDetail,
  mediaCategory: _categoryOf(m.mediaCategory?.value),
  senderName: m.senderStaffName,
  clientId: m.clientId,
  audio: _voiceOf(m.audio),
  answersParkedQuestion: m.answersParkedQuestion,
  wamid: m.whatsappMessageId,
  quoted: _quotedOf(m.quoted),
  customerReaction: m.customerReaction,
  studioReaction: m.studioReaction,
);

ChatMessage _messageOf(MessageDtoOutput m) => ChatMessage(
  id: m.id,
  sender: _senderOf(m.senderType.value) ?? MessageSender.staff,
  body: m.body,
  timestamp: m.timestamp,
  type: m.type.value,
  mediaUrl: m.mediaUrl,
  media: m.mediaUrl == null
      ? null
      : MessageMedia(
          url: m.mediaUrl!,
          downloadUrl: m.mediaDownloadUrl,
          mime: m.mediaMime,
          name: m.mediaName,
          bytes: m.mediaBytes,
          width: m.mediaWidth,
          height: m.mediaHeight,
        ),
  status: _deliveryOf(m.status?.value),
  errorDetail: m.errorDetail,
  mediaCategory: _categoryOf(m.mediaCategory?.value),
  senderName: m.senderStaffName,
  clientId: m.clientId,
  audio: _voiceOf(m.audio),
  answersParkedQuestion: m.answersParkedQuestion,
  wamid: m.whatsappMessageId,
  quoted: _quotedOf(m.quoted),
  customerReaction: m.customerReaction,
  studioReaction: m.studioReaction,
);

QuotedMessage? _quotedOf(MessageDtoOutputQuoted? q) => q == null
    ? null
    : QuotedMessage(id: q.id, sender: _senderOf(q.senderType.value) ?? MessageSender.client, senderName: q.senderStaffName, type: q.type.value, body: q.body);

VoiceInfo? _voiceOf(MessageDtoOutputAudio? a) => a == null
    ? null
    : VoiceInfo(duration: Duration(milliseconds: a.durationMs), waveform: a.waveform);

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

final chatsRepositoryProvider = Provider<ChatsRepository>(
  (ref) => ChatsRepository(ref.watch(apiClientProvider).api),
);
