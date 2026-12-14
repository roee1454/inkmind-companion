import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/live/live_events.dart';
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../data/chats_repository.dart';
import '../logic/thread_view.dart';
import 'chats_state.dart';

/// One open conversation: its summary, messages and the appointment it is about.
class ThreadState {
  const ThreadState({
    required this.chat,
    required this.messages,
    required this.hasMore,
    this.appointment,
    this.problems = ThreadProblems.none,
    this.busy = false,
    this.loadingOlder = false,
  });

  final ChatSummary chat;
  final List<ChatMessage> messages;
  final bool hasMore;
  final AppointmentBrief? appointment;
  final ThreadProblems problems;

  /// An action (take over, confirm…) is running.
  final bool busy;
  final bool loadingOlder;

  ThreadState copyWith({
    ChatSummary? chat,
    List<ChatMessage>? messages,
    bool? hasMore,
    AppointmentBrief? Function()? appointment,
    ThreadProblems? problems,
    bool? busy,
    bool? loadingOlder,
  }) => ThreadState(
    chat: chat ?? this.chat,
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    appointment: appointment == null ? this.appointment : appointment(),
    problems: problems ?? this.problems,
    busy: busy ?? this.busy,
    loadingOlder: loadingOlder ?? this.loadingOlder,
  );
}

final threadProvider =
    AsyncNotifierProvider.family<ThreadController, ThreadState, String>(
      ThreadController.new,
    );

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
    final appointment = await _appointment();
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
      appointment: appointment,
    );
  }

  Future<AppointmentBrief?> _appointment() async {
    try {
      return await _repo.activeAppointment(id);
    } on AppError {
      return null;
    }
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

  /// Silent refresh of the summary, the tail of the thread and the appointment.
  Future<void> refresh() async {
    final cur = state.value;
    if (cur == null || cur.busy) return;
    try {
      await ref.read(chatListProvider.notifier).refresh();
      final chat =
          ref
              .read(chatListProvider)
              .value
              ?.chats
              .where((c) => c.id == id)
              .firstOrNull ??
          cur.chat;
      final page = await _repo.messages(id);
      final older = cur.messages.where(
        (m) =>
            page.messages.isNotEmpty &&
            m.timestamp.isBefore(page.messages.first.timestamp),
      );
      final appt = await _appointment();
      state = AsyncData(
        cur.copyWith(
          chat: chat,
          messages: [...older, ...page.messages],
          appointment: () => appt,
        ),
      );
      if (chat.unreadCount > 0) unawaited(_markSeen());
    } on AppError {
      // Keep what is shown; the next tick tries again.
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
      state = AsyncData(
        cur.copyWith(
          messages: [...page.messages, ...cur.messages],
          hasMore: page.hasMore,
          loadingOlder: false,
        ),
      );
    } on AppError {
      state = AsyncData(cur.copyWith(loadingOlder: false));
    }
  }

  /// Sends a text. The message shows at once as sent; a failure marks it failed and raises the banner.
  Future<void> send(String text) async {
    final cur = state.value;
    if (cur == null) return;
    final pending = ChatMessage(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      sender: MessageSender.staff,
      body: text,
      timestamp: DateTime.now(),
      status: DeliveryStatus.sent,
    );
    state = AsyncData(
      cur.copyWith(
        messages: [...cur.messages, pending],
        problems: ThreadProblems.none,
      ),
    );
    try {
      final sent = await _repo.send(id, text);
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
        messages: [for (final m in cur.messages) m.id == localId ? with_ : m],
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
      final fresh = state.value ?? cur;
      state = AsyncData(fresh.copyWith(busy: false));
      await refresh();
      return null;
    } on AppError catch (e) {
      state = AsyncData((state.value ?? cur).copyWith(busy: false));
      return e.message;
    }
  }

  Future<String?> takeOver() => run((r) => r.takeOver(id));

  Future<String?> resume({String? instruction, bool answerNow = true}) =>
      run((r) => r.resume(id, instruction: instruction, answerNow: answerNow));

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
