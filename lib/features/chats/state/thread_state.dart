import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/live/live_events.dart';
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../data/chats_repository.dart';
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
  });

  final ChatSummary chat;
  final List<ChatMessage> messages;
  final bool hasMore;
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
  }) => ThreadState(
    chat: chat ?? this.chat,
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    problems: problems ?? this.problems,
    busy: busy ?? this.busy,
    loadingOlder: loadingOlder ?? this.loadingOlder,
  );
}

/// Disposed when the thread is closed, which stops its 30-second net and its live listener.
final threadProvider = AsyncNotifierProvider.autoDispose
    .family<ThreadController, ThreadState, String>(ThreadController.new);

class ThreadController extends AsyncNotifier<ThreadState> {
  ThreadController(this.id);
  final String id;
  Timer? _timer;

  ChatsRepository get _repo => ref.read(chatsRepositoryProvider);

  @override
  Future<ThreadState> build() async {
    ref.onDispose(() => _timer?.cancel());
    // The summary comes from the inbox list (loaded first); a deep link loads it itself.
    final list = await ref.read(chatListProvider.future);
    final chat = list.chats.where((c) => c.id == id).firstOrNull;
    if (chat == null)
      throw const AppError(
        code: 'not_found',
        message: 'השיחה לא נמצאה.',
        status: 404,
      );
    final page = await _repo.messages(id);
    unawaited(_markSeen());
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => refresh());
    ref.onDispose(
      listenToLiveEvents(
        ref.read(liveEventsProvider),
        matches: (e) =>
            e.type == LiveEvent.reconnected ||
            (const {
                  'message.created',
                  'message.updated',
                  'conversation.updated',
                }.contains(e.type) &&
                e.conversationId == id),
        onChange: refresh,
      ),
    );
    return ThreadState(
      chat: chat,
      messages: page.messages,
      hasMore: page.hasMore,
    );
  }

  Future<void> _markSeen() async {
    try {
      await _repo.markSeen(id);
      ref
          .read(chatListProvider.notifier)
          .patch(id, (c) => c.copyWith(unreadCount: 0));
    } on AppError {
      // Seen-marking is best effort.
    }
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
    if (cur == null || !cur.hasMore || cur.loadingOlder || cur.messages.isEmpty)
      return;
    state = AsyncData(cur.copyWith(loadingOlder: true));
    try {
      final page = await _repo.messages(
        id,
        before: cur.messages.first.timestamp,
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

  /// Sends a text. The message shows at once with a clock, becomes the server's copy when it is accepted,
  /// and stays (marked failed, with "try again") when it is not.
  Future<void> send(String text) async {
    final cur = state.value;
    if (cur == null) return;
    final pending = ChatMessage(
      id: '${ChatMessage.localIdPrefix}${DateTime.now().microsecondsSinceEpoch}',
      sender: MessageSender.staff,
      body: text,
      timestamp: DateTime.now(),
      status: DeliveryStatus.sending,
    );
    state = AsyncData(
      cur.copyWith(
        messages: [...cur.messages, pending],
        problems: ThreadProblems.none,
      ),
    );
    try {
      final sent = await _repo.send(id, text);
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
        ChatMessage(
          id: pending.id,
          sender: pending.sender,
          body: text,
          timestamp: pending.timestamp,
          status: DeliveryStatus.failed,
          errorDetail: e.message,
        ),
      );
    }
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
    await send(failed.body);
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
