import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/live/live_stream.dart';
import '../../bot_cards/state/bot_cards_state.dart';
import '../data/chat_models.dart';
import '../data/chats_repository.dart';

/// The inbox's filter chips.
enum ChatFilter {
  all('הכל'),
  waiting('ממתינות'),
  bot('בוט'),
  staff('צוות'),
  closed('סגורות');

  const ChatFilter(this.label);
  final String label;

  /// [cardWaiting]: a decision card of this conversation waits for staff.
  bool matches(ChatSummary c, {bool cardWaiting = false}) => switch (this) {
    ChatFilter.all => c.status != ChatStatus.closed,
    ChatFilter.waiting => c.needsStaff || c.draftWaiting || cardWaiting,
    ChatFilter.bot => c.botActive,
    ChatFilter.staff =>
      c.status != ChatStatus.closed && c.control != ChatControl.bot,
    ChatFilter.closed => c.status == ChatStatus.closed,
  };
}

/// The conversations as last loaded. [offline] means the last refresh failed and these are the ones kept from before.
class ChatListState {
  const ChatListState({required this.chats, this.offline = false});
  final List<ChatSummary> chats;
  final bool offline;
}

final chatListProvider =
    AsyncNotifierProvider<ChatListController, ChatListState>(
      ChatListController.new,
    );

class ChatListController extends AsyncNotifier<ChatListState> {
  @override
  Future<ChatListState> build() async {
    // Rows arrive whole on the live stream; the list loads again only when the stream cannot say what changed.
    final sub = ref.read(liveStreamProvider).frames.listen(_onLive);
    ref.onDispose(sub.cancel);
    final first = await ref.read(chatsRepositoryProvider).list();
    return ChatListState(chats: _sorted(first));
  }

  void _onLive(LiveFrame frame) {
    switch (frame) {
      case LiveReset():
        unawaited(refresh());
      case LiveChanges(:final changes):
        final rows = [
          for (final c in changes)
            if (c.entity == 'conversation') c,
        ];
        if (rows.isEmpty) return;
        try {
          _apply(rows);
        } on Object {
          // A row this version cannot read (a newer server): load the list the slow way.
          unawaited(refresh());
        }
    }
  }

  void _apply(List<LiveChange> rows) {
    final cur = state.value;
    if (cur == null) return;
    final byId = {for (final c in cur.chats) c.id: c};
    for (final r in rows) {
      final data = r.data;
      if (r.deleted) {
        byId.remove(r.id);
      } else if (data != null) {
        byId[r.id] = chatSummaryFromJson(data);
      }
    }
    state = AsyncData(ChatListState(chats: _sorted(byId.values.toList())));
  }

  static List<ChatSummary> _sorted(List<ChatSummary> l) => [...l]
    ..sort(
      (a, b) => (b.lastMessageAt ?? DateTime(0)).compareTo(
        a.lastMessageAt ?? DateTime(0),
      ),
    );

  /// Reloads without blanking the list; a failure keeps what is shown and marks it offline.
  Future<void> refresh() async {
    final previous = state.value;
    try {
      final fresh = await ref.read(chatsRepositoryProvider).list();
      state = AsyncData(ChatListState(chats: _sorted(fresh)));
    } on AppError catch (e) {
      if (previous == null) {
        state = AsyncError(e, StackTrace.current);
      } else if (e.code == AppError.network.code || (e.status ?? 0) >= 500) {
        state = AsyncData(ChatListState(chats: previous.chats, offline: true));
      }
    }
  }

  /// Retry after a failed first load.
  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future.catchError((_) => const ChatListState(chats: []));
  }

  /// Updates one row in place (opening a thread clears its unread badge, a send changes the preview).
  void patch(String id, ChatSummary Function(ChatSummary) change) {
    final cur = state.value;
    if (cur == null) return;
    state = AsyncData(
      ChatListState(
        chats: [for (final c in cur.chats) c.id == id ? change(c) : c],
        offline: cur.offline,
      ),
    );
  }
}

class ChatQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

class ChatFilterChoice extends Notifier<ChatFilter> {
  @override
  ChatFilter build() => ChatFilter.all;
  void set(ChatFilter f) => state = f;
}

final chatQueryProvider = NotifierProvider<ChatQuery, String>(ChatQuery.new);
final chatFilterProvider = NotifierProvider<ChatFilterChoice, ChatFilter>(
  ChatFilterChoice.new,
);

/// The conversations with an open decision card, by conversation id and by customer id (a card of a customer without
/// a conversation id).
final chatsWithCardsProvider = Provider<Set<String>>((ref) {
  final cards = ref.watch(botCardsProvider).value ?? const [];
  return {for (final c in cards) c.conversationId ?? c.customerId};
});

bool hasCard(Set<String> withCards, ChatSummary c) => withCards.contains(c.id) || withCards.contains(c.customerId);

/// The conversations after the filter chip and the search box. Null while loading.
final visibleChatsProvider = Provider<List<ChatSummary>?>((ref) {
  final list = ref.watch(chatListProvider).value;
  if (list == null) return null;
  final withCards = ref.watch(chatsWithCardsProvider);
  final filter = ref.watch(chatFilterProvider);
  final q = ref.watch(chatQueryProvider).trim().toLowerCase();
  return [
    for (final c in list.chats)
      if (filter.matches(c, cardWaiting: hasCard(withCards, c)) &&
          (q.isEmpty ||
              c.customerName.toLowerCase().contains(q) ||
              c.customerPhone
                  .replaceAll('-', '')
                  .contains(q.replaceAll('-', '')) ||
              c.lastMessagePreview.toLowerCase().contains(q)))
        c,
  ];
});

/// How many conversations wait for a person: a handover, a bot draft to approve, or a decision card.
final waitingCountProvider = Provider<int>((ref) {
  final withCards = ref.watch(chatsWithCardsProvider);
  return ref.watch(chatListProvider).value?.chats.where((c) => ChatFilter.waiting.matches(c, cardWaiting: hasCard(withCards, c))).length ?? 0;
});

/// What the bottom bar badge shows.
final unreadTotalProvider = Provider<int>(
  (ref) =>
      ref
          .watch(chatListProvider)
          .value
          ?.chats
          .fold<int>(0, (n, c) => n + c.unreadCount) ??
      0,
);
