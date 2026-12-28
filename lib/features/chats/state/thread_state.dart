import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/live/live_stream.dart';
import '../../../ui/ui.dart';
import '../../past_chats/data/past_chat_models.dart';
import '../../past_chats/data/past_chats_repository.dart';
import '../data/chat_models.dart';
import '../data/chats_repository.dart';
import '../logic/client_id.dart';
import '../logic/thread_merge.dart';
import '../logic/thread_view.dart';
import 'chats_state.dart';

/// One open conversation: its summary and messages.
class ThreadState {
  const ThreadState({
    required this.chat,
    required this.messages,
    required this.hasMore,
    this.problems = ThreadProblems.none,
    this.busy = false,
    this.loadingOlder = false,
    this.past,
  });

  final ChatSummary chat;
  final List<ChatMessage> messages;
  final bool hasMore;

  /// What was written in WhatsApp before the studio worked here, as far as it was read. Null until everything of the
  /// conversation itself is here, and for a conversation without a past.
  final PastMessagesPage? past;

  /// There is something further up: older messages, or the past before them.
  bool get goesBack => hasMore || chat.pastChatId != null && (past?.hasMore ?? true);
  final ThreadProblems problems;

  /// An action (take over, confirm…) is running.
  final bool busy;
  final bool loadingOlder;

  ThreadState copyWith({
    ChatSummary? chat,
    List<ChatMessage>? messages,
    bool? hasMore,
    ThreadProblems? problems,
    bool? busy,
    bool? loadingOlder,
    PastMessagesPage? past,
  }) => ThreadState(
    chat: chat ?? this.chat,
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    problems: problems ?? this.problems,
    busy: busy ?? this.busy,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    past: past ?? this.past,
  );
}

/// Disposed when the thread is closed, which stops its live listener.
final threadProvider = AsyncNotifierProvider.autoDispose
    .family<ThreadController, ThreadState, String>(ThreadController.new);

/// The message that the next one sent in a conversation answers; null for none.
final answeringProvider = NotifierProvider.autoDispose.family<Answering, QuotedMessage?, String>(Answering.new);

class Answering extends Notifier<QuotedMessage?> {
  Answering(this.chatId);
  final String chatId;

  @override
  QuotedMessage? build() => null;

  void to(ChatMessage message) => state = QuotedMessage.of(message);
  void none() => state = null;

  /// What the message on its way answers; the one after it answers nothing.
  QuotedMessage? take() {
    final now = state;
    state = null;
    return now;
  }
}

class ThreadController extends AsyncNotifier<ThreadState> {
  ThreadController(this.id);
  final String id;

  ChatsRepository get _repo => ref.read(chatsRepositoryProvider);

  /// Whose name is on what is sent from here, as on the server's copy of it.
  String? get _me => ref.read(myNameProvider);

  @override
  Future<ThreadState> build() async {
    // The summary comes from the inbox list (loaded first); a deep link loads it itself.
    final list = await ref.read(chatListProvider.future);
    final chat = list.chats.where((c) => c.id == id).firstOrNull;
    if (chat == null)
      throw const AppError(
        code: 'not_found',
        message: 'השיחה לא נמצאה.',
        status: 404,
      );
    // Listening starts before the page loads, and what lands meanwhile is put on top of the page.
    final early = <LiveFrame>[];
    var loaded = false;
    final sub = ref.read(liveStreamProvider).frames.listen((f) => loaded ? _onLive(f) : early.add(f));
    ref.onDispose(sub.cancel);
    final page = await _repo.messages(id);
    // A short conversation never scrolls, so what came before it is loaded with it.
    final past = page.hasMore ? null : await _pastOf(chat);
    loaded = true;
    unawaited(_markSeen());
    var messages = page.messages;
    for (final f in early) {
      try {
        if (f is LiveChanges) messages = _applyMessages(messages, f.changes);
      } on Object {
        // Unreadable: the page already holds what it could.
      }
    }
    return ThreadState(
      chat: chat,
      messages: messages,
      hasMore: page.hasMore,
      past: past,
    );
  }

  /// The WhatsApp messages before [before], or the newest of them. The conversation opens without them when they fail.
  Future<PastMessagesPage?> _pastOf(ChatSummary chat, {String? before}) async {
    final pastId = chat.pastChatId;
    if (pastId == null) return null;
    try {
      return await ref.read(pastChatsRepositoryProvider).messages(pastId, before: before);
    } on AppError {
      return null;
    }
  }

  void _onLive(LiveFrame frame) {
    final cur = state.value;
    if (cur == null) return;
    switch (frame) {
      case LiveReset():
        unawaited(refresh());
      case LiveChanges(:final changes):
        final List<ChatMessage> messages;
        var chat = cur.chat;
        try {
          messages = _applyMessages(cur.messages, changes);
          for (final c in changes) {
            final data = c.data;
            if (c.entity == 'conversation' && c.id == id && data != null) chat = chatSummaryFromJson(data);
          }
        } on Object {
          // A row this version cannot read (a newer server): load the thread the slow way.
          unawaited(refresh());
          return;
        }
        if (identical(messages, cur.messages) && identical(chat, cur.chat)) return;
        state = AsyncData(cur.copyWith(chat: chat, messages: messages));
        // The thread is open on screen, so what just arrived is seen.
        if (chat.unreadCount > 0 && !identical(chat, cur.chat)) unawaited(_markSeen());
    }
  }

  List<ChatMessage> _applyMessages(List<ChatMessage> messages, List<LiveChange> changes) {
    var out = messages;
    for (final c in changes) {
      final data = c.data;
      if (c.entity != 'message' || c.conversationId != id) continue;
      if (c.deleted) {
        out = [
          for (final m in out)
            if (m.id != c.id) m,
        ];
      } else if (data != null) {
        out = upsertMessage(out, chatMessageFromJson(data));
      }
    }
    return out;
  }

  Future<void> _markSeen() async {
    try {
      await _repo.markSeen(id);
      ref
          .read(chatListProvider.notifier)
          .patch(id, (c) => c.copyWith(unreadCount: 0, markedUnread: false));
    } on AppError {
      // Seen-marking is best effort.
    }
  }

  /// A message this device sent another way (the answer to a parked question), shown at once; the live stream's copy
  /// replaces it.
  void received(ChatMessage message) {
    final cur = state.value;
    if (cur != null) state = AsyncData(cur.copyWith(messages: upsertMessage(cur.messages, message)));
  }

  /// Silent refresh of the summary and the tail of the thread.
  Future<void> refresh() async {
    final cur = state.value;
    if (cur == null || cur.busy) return;
    try {
      // The summary and the messages load side by side, not one after the other.
      final (_, page) = await (
        ref.read(chatListProvider.notifier).refresh(),
        _repo.messages(id),
      ).wait;
      if (!ref.mounted) return;
      final latest = state.value ?? cur;
      final chat =
          ref
              .read(chatListProvider)
              .value
              ?.chats
              .where((c) => c.id == id)
              .firstOrNull ??
          latest.chat;
      state = AsyncData(
        latest.copyWith(
          chat: chat,
          messages: mergeThreadPage(latest.messages, page.messages),
        ),
      );
      if (chat.unreadCount > 0) unawaited(_markSeen());
    } on AppError {
      // Keep what is shown; the next tick tries again.
    } on ParallelWaitError<dynamic, dynamic> {
      // One of the two loads failed: keep what is shown; the next tick tries again.
    }
  }

  Future<void> loadOlder() async {
    final cur = state.value;
    if (cur != null && !cur.hasMore) return _loadPast(cur);
    // The server pages from a message it knows.
    final oldest = cur?.messages.where((m) => !m.local).firstOrNull;
    if (cur == null || !cur.hasMore || cur.loadingOlder || oldest == null) return;
    state = AsyncData(cur.copyWith(loadingOlder: true));
    try {
      final page = await _repo.messages(
        id,
        before: oldest.id,
      );
      if (!ref.mounted) return;
      final latest = state.value ?? cur;
      state = AsyncData(
        latest.copyWith(
          messages: [...page.messages, ...latest.messages],
          hasMore: page.hasMore,
          loadingOlder: false,
        ),
      );
    } on AppError {
      if (ref.mounted) {
        state = AsyncData((state.value ?? cur).copyWith(loadingOlder: false));
      }
    }
  }

  Future<void> _loadPast(ThreadState cur) async {
    if (!cur.goesBack || cur.loadingOlder) return;
    state = AsyncData(cur.copyWith(loadingOlder: true));
    final page = await _pastOf(cur.chat, before: cur.past?.messages.firstOrNull?.id);
    if (!ref.mounted) return;
    state = AsyncData(
      (state.value ?? cur).copyWith(
        loadingOlder: false,
        past: page == null ? null : PastMessagesPage(messages: [...page.messages, ...?cur.past?.messages], hasMore: page.hasMore),
      ),
    );
  }

  /// Loads further back until the message [messageId] is here (a quote leads to it). False when it is not in the
  /// conversation, or so far back that nobody waits for it.
  Future<bool> reach(String messageId) async {
    for (var page = 0; page < 10; page++) {
      final cur = state.value;
      if (cur == null) return false;
      if (cur.messages.any((m) => m.id == messageId)) return true;
      if (!cur.hasMore || cur.loadingOlder) return false;
      final had = cur.messages.length;
      await loadOlder();
      if (!ref.mounted || state.value?.messages.length == had) return false;
    }
    return false;
  }

  /// Puts [emoji] on [message] for the customer to see, or takes the studio's emoji off (null). It shows at once, and
  /// goes back when the server refuses; the answer is then its words.
  Future<String?> react(ChatMessage message, String? emoji) async {
    void show(String? e) {
      final cur = state.value;
      if (cur != null && ref.mounted) {
        state = AsyncData(cur.copyWith(messages: [for (final m in cur.messages) m.id == message.id ? m.copyWith(studioReaction: () => e) : m]));
      }
    }

    show(emoji);
    try {
      final fresh = await _repo.react(message.id, emoji);
      if (ref.mounted) show(fresh.studioReaction);
      return null;
    } on AppError catch (e) {
      show(message.studioReaction);
      return e.message;
    }
  }

  /// Sends a text. The message shows at once with a clock, becomes the server's copy when it is accepted,
  /// and stays (marked failed, with "try again") when it is not.
  /// [clientId] is given for "try again", so a send whose answer was lost is not sent twice. [answers] is the message it
  /// quotes.
  Future<void> send(String text, {String? clientId, QuotedMessage? answers}) async {
    final cur = state.value;
    if (cur == null) return;
    final key = clientId ?? newClientId();
    final pending = ChatMessage(
      id: '${ChatMessage.localIdPrefix}$key',
      sender: MessageSender.staff,
      senderName: _me,
      body: text,
      timestamp: DateTime.now(),
      status: DeliveryStatus.sending,
      clientId: key,
      quoted: answers,
    );
    state = AsyncData(
      cur.copyWith(
        messages: [...cur.messages, pending],
        problems: ThreadProblems.none,
      ),
    );
    try {
      final sent = await _repo.send(id, text, clientId: key, replyToWamid: answers?.wamid);
      if (!ref.mounted) return;
      _replace(pending.id, sent);
      ref
          .read(chatListProvider.notifier)
          .patch(
            id,
            (c) => c.copyWith(
              lastMessagePreview: text,
              lastMessageAt: sent.timestamp,
              lastMessageSender: MessageSender.staff,
            ),
          );
    } on AppError catch (e) {
      if (!ref.mounted) return;
      _replace(
        pending.id,
        pending.copyWith(status: DeliveryStatus.failed, errorDetail: e.message),
      );
    }
  }

  /// Sends a recording as a voice note, shown at once with a clock like a text (see [send]).
  Future<void> sendVoice(VoiceClip clip, {String? clientId, QuotedMessage? answers}) async {
    final cur = state.value;
    if (cur == null) return;
    final key = clientId ?? newClientId();
    ChatMessage local(DeliveryStatus status, [String? error]) => ChatMessage(
      id: '${ChatMessage.localIdPrefix}$key',
      sender: MessageSender.staff,
      senderName: _me,
      body: '',
      type: 'audio',
      timestamp: DateTime.now(),
      status: status,
      errorDetail: error,
      clientId: key,
      localVoice: clip,
      quoted: answers,
    );
    final pending = local(DeliveryStatus.sending);
    state = AsyncData(
      cur.copyWith(messages: [...cur.messages, pending], problems: ThreadProblems.none),
    );
    try {
      final sent = await _repo.sendVoice(id, clip, clientId: key, replyToWamid: answers?.wamid);
      if (!ref.mounted) return;
      _replace(pending.id, sent);
      ref
          .read(chatListProvider.notifier)
          .patch(
            id,
            (c) => c.copyWith(
              lastMessagePreview: 'הודעה קולית',
              lastMessageAt: sent.timestamp,
              lastMessageSender: MessageSender.staff,
            ),
          );
    } on AppError catch (e) {
      if (!ref.mounted) return;
      _replace(pending.id, local(DeliveryStatus.failed, e.message));
    }
  }

  /// Sends a file, drawn at once from its bytes with the upload's progress; like a text it becomes the server's copy,
  /// or stays marked failed with "try again", which sends it again under the same [clientId].
  Future<void> sendAttachment(PickedAttachment file, {String caption = '', String? clientId, QuotedMessage? answers}) async {
    final cur = state.value;
    if (cur == null) return;
    final key = clientId ?? newClientId();
    final pending = ChatMessage(
      id: '${ChatMessage.localIdPrefix}$key',
      sender: MessageSender.staff,
      senderName: _me,
      body: caption,
      timestamp: DateTime.now(),
      type: file.isPicture ? 'image' : 'document',
      status: DeliveryStatus.sending,
      clientId: key,
      attachment: file,
      progress: 0,
      quoted: answers,
    );
    state = AsyncData(cur.copyWith(messages: [...cur.messages, pending], problems: ThreadProblems.none));
    try {
      final sent = await _repo.sendAttachment(
        id,
        file,
        caption: caption,
        clientId: key,
        replyToWamid: answers?.wamid,
        onProgress: (p) => _patchLocal(pending.id, (m) => m.copyWith(progress: p)),
      );
      if (!ref.mounted) return;
      // The picture stays drawn from the bytes already here, instead of loading again from storage.
      _replace(pending.id, sent.copyWith(attachment: file));
      ref
          .read(chatListProvider.notifier)
          .patch(
            id,
            (c) => c.copyWith(
              lastMessagePreview: caption.isNotEmpty ? caption : (sent.isImage ? 'תמונה' : file.name),
              lastMessageAt: sent.timestamp,
              lastMessageSender: MessageSender.staff,
            ),
          );
    } on AppError catch (e) {
      if (!ref.mounted) return;
      _patchLocal(
        pending.id,
        (m) => m.copyWith(status: DeliveryStatus.failed, errorDetail: e.message, clearProgress: true),
      );
    }
  }

  void _patchLocal(String localId, ChatMessage Function(ChatMessage m) patch) {
    final cur = state.value;
    if (cur == null || !ref.mounted) return;
    state = AsyncData(cur.copyWith(messages: [for (final m in cur.messages) m.id == localId ? patch(m) : m]));
  }

  /// Sends a failed message again.
  Future<void> retry(ChatMessage failed) async {
    final cur = state.value;
    if (cur == null) return;
    state = AsyncData(
      cur.copyWith(
        messages: [
          for (final m in cur.messages)
            if (m.id != failed.id) m,
        ],
      ),
    );
    final voice = failed.localVoice;
    final file = failed.attachment;
    if (voice != null) {
      await sendVoice(voice, clientId: failed.clientId, answers: failed.quoted);
    } else if (file != null) {
      await sendAttachment(file, caption: failed.body, clientId: failed.clientId, answers: failed.quoted);
    } else {
      await send(failed.body, clientId: failed.clientId, answers: failed.quoted);
    }
  }

  void _replace(String localId, ChatMessage with_) {
    final cur = state.value;
    if (cur == null) return;
    state = AsyncData(
      cur.copyWith(
        messages: replaceLocal(cur.messages, localId, with_),
      ),
    );
  }

  /// Runs a server action, then reloads. Returns the error text, or null on success.
  Future<String?> run(
    Future<void> Function(ChatsRepository repo) action, {
    ChatStatus? becomes,
  }) async {
    final cur = state.value;
    if (cur == null) return null;
    state = AsyncData(cur.copyWith(busy: true));
    try {
      await action(_repo);
      await ref.read(chatListProvider.notifier).refresh();
      if (!ref.mounted) return null;
      final fresh = state.value ?? cur;
      state = AsyncData(fresh.copyWith(busy: false));
      await refresh();
      return null;
    } on AppError catch (e) {
      if (ref.mounted) {
        state = AsyncData((state.value ?? cur).copyWith(busy: false));
      }
      return e.message;
    }
  }

  Future<String?> takeOver() => run((r) => r.takeOver(id));

  Future<String?> resume({bool answerNow = true}) =>
      run((r) => r.resume(id, answerNow: answerNow));

  Future<String?> pause(DateTime until) => run((r) => r.pause(id, until));

  Future<String?> block() => run((r) => r.block(id));

  Future<String?> unblock() => run((r) => r.unblock(id));

  /// A template send that WhatsApp refused leaves the thread with a "pick another template" card.
  Future<String?> sendTemplate(
    MessageTemplate template,
    List<String> values,
  ) async {
    final err = await run(
      (r) => r.sendTemplate(id, template: template, values: values),
    );
    final cur = state.value;
    if (err != null && cur != null)
      state = AsyncData(
        cur.copyWith(
          problems: ThreadProblems(
            templateRejected: true,
            uploadError: cur.problems.uploadError,
          ),
        ),
      );
    return err;
  }

  void setProblems(ThreadProblems p) {
    final cur = state.value;
    if (cur != null) state = AsyncData(cur.copyWith(problems: p));
  }
}
