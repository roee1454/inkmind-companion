import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../chats/state/chats_state.dart';
import '../data/past_chat_models.dart';
import '../data/past_chats_repository.dart';

/// Which past chats became conversations. A chat leaves the archive when its customer or the studio writes, and the live
/// stream brings that as a conversation: whoever lists the archive watches this.
final joinedPastChatsProvider = Provider<Map<String, String>>(
  (ref) => {for (final c in ref.watch(chatListProvider).value?.chats ?? const []) ?c.pastChatId: c.id},
);

/// The part of [joinedPastChatsProvider] that says something changed.
int _joined(Ref ref) => ref.watch(joinedPastChatsProvider.select((m) => m.length));

/// How many chats wait in the history archive.
final pastCountProvider = FutureProvider<int>((ref) async {
  _joined(ref);
  return (await ref.watch(pastChatsRepositoryProvider).list(limit: 1)).total;
});

/// The search of the history page.
class PastQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v.trim();
}

final pastQueryProvider = NotifierProvider<PastQuery, String>(PastQuery.new);

class PastChatsState {
  const PastChatsState({required this.chats, required this.total, required this.cursor, this.moreFailed = false});

  final List<PastChat> chats;
  final int total;
  final String? cursor;
  final bool moreFailed;

  bool get hasMore => cursor != null;
}

/// The history archive as far as it was read, with the search of [pastQueryProvider].
final pastChatsProvider = AsyncNotifierProvider<PastChatsController, PastChatsState>(PastChatsController.new);

class PastChatsController extends AsyncNotifier<PastChatsState> {
  bool _loading = false;

  @override
  Future<PastChatsState> build() async {
    _joined(ref);
    _loading = false;
    final page = await ref.watch(pastChatsRepositoryProvider).list(query: ref.watch(pastQueryProvider));
    return PastChatsState(chats: page.chats, total: page.total, cursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || _loading || state.isLoading) return;
    _loading = true;
    final query = ref.read(pastQueryProvider);
    bool stale() => !ref.mounted || state.isLoading || !identical(state.value, cur);
    try {
      final page = await ref.read(pastChatsRepositoryProvider).list(query: query, cursor: cur.cursor);
      if (!stale()) state = AsyncData(PastChatsState(chats: [...cur.chats, ...page.chats], total: page.total, cursor: page.nextCursor));
    } on AppError {
      if (!stale()) state = AsyncData(PastChatsState(chats: cur.chats, total: cur.total, cursor: cur.cursor, moreFailed: true));
    } finally {
      _loading = false;
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on AppError {
      // What is shown stays; the page says so when there is nothing to show.
    }
  }
}

/// What a search in the inbox finds in the history, a few rows of it. Null while there is nothing to look for.
final pastMatchesProvider = FutureProvider.autoDispose<PastChatsPage?>((ref) async {
  final query = ref.watch(chatQueryProvider).trim();
  if (query.isEmpty) return null;
  _joined(ref);
  // A pause in the typing first: the server does the searching.
  var gone = false;
  ref.onDispose(() => gone = true);
  await Future<void>.delayed(const Duration(milliseconds: 300));
  return gone ? null : ref.read(pastChatsRepositoryProvider).list(query: query, limit: 5);
});

/// One open chat of the history.
class PastThread {
  const PastThread({required this.chat, required this.messages, required this.hasMore, this.loadingOlder = false});

  final PastChat chat;
  final List<PastMessage> messages;
  final bool hasMore;
  final bool loadingOlder;
}

final pastThreadProvider = AsyncNotifierProvider.autoDispose.family<PastThreadController, PastThread, String>(PastThreadController.new);

class PastThreadController extends AsyncNotifier<PastThread> {
  PastThreadController(this.id);
  final String id;

  @override
  Future<PastThread> build() async {
    final repo = ref.watch(pastChatsRepositoryProvider);
    final (chat, page) = await (repo.get(id), repo.messages(id)).wait;
    return PastThread(chat: chat, messages: page.messages, hasMore: page.hasMore);
  }

  Future<void> loadOlder() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || cur.loadingOlder) return;
    state = AsyncData(PastThread(chat: cur.chat, messages: cur.messages, hasMore: true, loadingOlder: true));
    try {
      final page = await ref.read(pastChatsRepositoryProvider).messages(id, before: cur.messages.first.id);
      if (ref.mounted) state = AsyncData(PastThread(chat: cur.chat, messages: [...page.messages, ...cur.messages], hasMore: page.hasMore));
    } on AppError {
      if (ref.mounted) state = AsyncData(cur);
    }
  }
}
