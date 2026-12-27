import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/live/live_stream.dart';
import '../../bot_cards/state/bot_cards_state.dart';
import '../data/chat_models.dart';
import '../data/chats_repository.dart';

/// The inbox's filter chips. What waits for a person is not a filter: it is the decisions page, behind the strip at
/// the top of the inbox.
enum ChatFilter {
  all('הכל'),
  bot('בוט'),
  staff('צוות'),
  archive('ארכיון');

  const ChatFilter(this.label);
  final String label;

  bool matches(ChatSummary c) => switch (this) {
    ChatFilter.all => !c.putAway,
    ChatFilter.bot => !c.putAway && c.botActive,
    ChatFilter.staff => !c.putAway && c.control != ChatControl.bot,
    ChatFilter.archive => c.putAway,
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

  /// Marks a conversation in the inbox. The row changes at once, and goes back to what it was when the server refuses.
  /// Returns the server's words then, or null.
  Future<String?> mark(String id, {bool? unread, bool? archived, bool? pinned, bool? muted}) {
    final me = ref.read(myStaffIdProvider);
    List<String> own(List<String> all, bool? on) => on == null || me == null ? all : [for (final s in all) if (s != me) s, if (on) me];
    return _change(
      id,
      (c) => c.copyWith(
        markedUnread: unread,
        archivedAt: archived == null ? null : () => archived ? DateTime.now() : null,
        pinnedBy: own(c.pinnedBy, pinned),
        mutedBy: own(c.mutedBy, muted),
      ),
      (repo) => repo.mark(id, unread: unread, archived: archived, pinned: pinned, muted: muted),
    );
  }

  /// Marks a conversation as read without opening it.
  Future<String?> seen(String id) => _change(id, (c) => c.copyWith(unreadCount: 0, markedUnread: false), (repo) async {
    await repo.markSeen(id);
    return null;
  });

  /// Changes a row at once with [change], asks the server with [ask], and shows the row it answers with.
  Future<String?> _change(String id, ChatSummary Function(ChatSummary) change, Future<ChatSummary?> Function(ChatsRepository repo) ask) async {
    final before = state.value?.chats.where((c) => c.id == id).firstOrNull;
    patch(id, change);
    try {
      final fresh = await ask(ref.read(chatsRepositoryProvider));
      if (fresh != null && ref.mounted) patch(id, (_) => fresh);
      return null;
    } on AppError catch (e) {
      if (before != null && ref.mounted) {
        // Only the marks: a message that came meanwhile stays.
        patch(
          id,
          (c) => c.copyWith(
            unreadCount: before.unreadCount,
            markedUnread: before.markedUnread,
            archivedAt: () => before.archivedAt,
            pinnedBy: before.pinnedBy,
            mutedBy: before.mutedBy,
          ),
        );
      }
      return e.message;
    }
  }

  /// Runs a server action on a conversation from the list, then loads the list again. Returns the error text, or null.
  Future<String?> run(Future<void> Function(ChatsRepository repo) action) async {
    try {
      await action(ref.read(chatsRepositoryProvider));
    } on AppError catch (e) {
      return e.message;
    }
    if (ref.mounted) await refresh();
    return null;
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

/// The conversations after the filter chip and the search box, the member's pinned ones first. A search from "all" also
/// finds what is in the archive. Null while loading.
final visibleChatsProvider = Provider<List<ChatSummary>?>((ref) {
  final list = ref.watch(chatListProvider).value;
  if (list == null) return null;
  final filter = ref.watch(chatFilterProvider);
  final q = ref.watch(chatQueryProvider).trim().toLowerCase();
  final me = ref.watch(myStaffIdProvider);
  final found = [
    for (final c in list.chats)
      if ((filter.matches(c) || filter == ChatFilter.all && q.isNotEmpty) &&
          (q.isEmpty ||
              c.customerName.toLowerCase().contains(q) ||
              c.customerPhone
                  .replaceAll('-', '')
                  .contains(q.replaceAll('-', '')) ||
              c.lastMessagePreview.toLowerCase().contains(q)))
        c,
  ];
  bool top(ChatSummary c) => !c.putAway && c.pinnedFor(me);
  return [
    for (final c in found)
      if (top(c)) c,
    for (final c in found)
      if (!top(c)) c,
  ];
});

/// What the bottom bar badge shows. A conversation marked as unread by hand counts as one message; the archive is quiet.
final unreadTotalProvider = Provider<int>(
  (ref) =>
      ref
          .watch(chatListProvider)
          .value
          ?.chats
          .where((c) => !c.putAway)
          .fold<int>(0, (n, c) => n + (c.unreadCount > 0 ? c.unreadCount : c.markedUnread ? 1 : 0)) ??
      0,
);
