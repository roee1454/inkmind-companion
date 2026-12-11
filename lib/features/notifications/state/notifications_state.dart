import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../data/notification_models.dart';
import '../data/notifications_repository.dart';

/// The page's tabs. "הכל" lists every kind; the others filter on the server by kind.
enum NotificationTab {
  all('הכל'),
  whatsapp('וואטסאפ'),
  system('מערכת');

  const NotificationTab(this.label);
  final String label;

  /// The kind the server filters on; null for "all".
  NotificationKind? get kind => switch (this) {
    NotificationTab.all => null,
    NotificationTab.whatsapp => NotificationKind.whatsapp,
    NotificationTab.system => NotificationKind.system,
  };

  NotificationSelector get selector => kind == null
      ? const NotificationSelector.everything()
      : NotificationSelector.kind(kind!);

  int unread(UnreadCounts c) => switch (this) {
    NotificationTab.all => c.total,
    NotificationTab.whatsapp => c.whatsapp,
    NotificationTab.system => c.system,
  };
}

class NotificationTabChoice extends Notifier<NotificationTab> {
  @override
  NotificationTab build() => NotificationTab.all;
  void set(NotificationTab t) => state = t;
}

final notificationTabProvider =
    NotifierProvider<NotificationTabChoice, NotificationTab>(
      NotificationTabChoice.new,
    );

/// The notifications of the open tab as last loaded. [offline] means the last refresh failed and these are the ones kept from before.
class NotificationListState {
  const NotificationListState({
    required this.items,
    this.nextCursor,
    this.offline = false,
    this.loadingMore = false,
    this.moreFailed = false,
  });

  final List<AppNotification> items;
  final String? nextCursor;
  final bool offline;
  final bool loadingMore;

  /// The last "load more" failed; the footer offers a retry instead of loading again by itself.
  final bool moreFailed;

  bool get hasMore => nextCursor != null;
  int get unread => items.where((n) => !n.read).length;

  NotificationListState copyWith({
    List<AppNotification>? items,
    bool? offline,
    bool? loadingMore,
    bool? moreFailed,
  }) => NotificationListState(
    items: items ?? this.items,
    nextCursor: nextCursor,
    offline: offline ?? this.offline,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
  );
}

/// How often the open page asks again. The server also pushes events, but this app polls like the inbox does.
const notificationsPollInterval = Duration(seconds: 30);

final notificationListProvider =
    AsyncNotifierProvider<NotificationListController, NotificationListState>(
      NotificationListController.new,
      retry: (_, _) => null,
    );

class NotificationListController extends AsyncNotifier<NotificationListState> {
  Timer? _timer;
  NotificationsRepository get _repo =>
      ref.read(notificationsRepositoryProvider);

  /// Switching tab loads that tab from its first page; the same list is kept (and refreshed in the background) otherwise.
  @override
  Future<NotificationListState> build() async {
    ref.onDispose(() => _timer?.cancel());
    final tab = ref.watch(notificationTabProvider);
    final page = await _repo.list(kind: tab.kind);
    _timer = Timer.periodic(notificationsPollInterval, (_) => refresh());
    return NotificationListState(
      items: page.items,
      nextCursor: page.nextCursor,
    );
  }

  NotificationTab get _tab => ref.read(notificationTabProvider);

  /// Reloads without blanking the list; a failure keeps what is shown and marks it offline.
  Future<void> refresh() async {
    final previous = state.value;
    final tab = _tab;
    try {
      final page = await _repo.list(kind: tab.kind);
      if (tab != _tab) return;
      state = AsyncData(
        NotificationListState(items: page.items, nextCursor: page.nextCursor),
      );
      ref.invalidate(unreadCountsProvider);
    } on AppError catch (e) {
      if (previous == null) {
        state = AsyncError(e, StackTrace.current);
      } else if (e.code == AppError.network.code || (e.status ?? 0) >= 500) {
        state = AsyncData(previous.copyWith(offline: true));
      }
    }
  }

  /// Retry after a failed first load.
  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future.catchError((_) => const NotificationListState(items: []));
  }

  /// The next page, appended. A failure keeps the list and lets the footer offer a retry.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true, moreFailed: false));
    try {
      final page = await _repo.list(
        kind: _tab.kind,
        cursor: current.nextCursor,
      );
      final seen = {for (final n in current.items) n.id};
      state = AsyncData(
        NotificationListState(
          items: [
            ...current.items,
            for (final n in page.items)
              if (!seen.contains(n.id)) n,
          ],
          nextCursor: page.nextCursor,
        ),
      );
    } on AppError {
      state = AsyncData(current.copyWith(loadingMore: false, moreFailed: true));
    }
  }

  /// Marks one as read. The row changes at once; a failure puts it back and throws the [AppError] for the screen to show.
  Future<void> markRead(AppNotification n) async {
    if (n.read) return;
    final before = state.value;
    _replace(n.id, (x) => x.copyWith(read: true));
    try {
      await _repo.markRead(NotificationSelector.ids([n.id]));
      ref.invalidate(unreadCountsProvider);
    } on AppError {
      if (before != null) state = AsyncData(before);
      rethrow;
    }
  }

  /// Marks everything of the open tab as read, including what is not loaded yet.
  Future<void> markAllRead() async {
    final before = state.value;
    if (before != null)
      state = AsyncData(
        before.copyWith(
          items: [for (final n in before.items) n.copyWith(read: true)],
        ),
      );
    try {
      await _repo.markRead(_tab.selector);
      ref.invalidate(unreadCountsProvider);
    } on AppError {
      if (before != null) state = AsyncData(before);
      rethrow;
    }
  }

  /// Deletes one for everyone. The row leaves at once; a failure puts it back.
  Future<void> remove(AppNotification n) async {
    final before = state.value;
    if (before != null)
      state = AsyncData(
        before.copyWith(
          items: [
            for (final x in before.items)
              if (x.id != n.id) x,
          ],
        ),
      );
    try {
      await _repo.delete(NotificationSelector.ids([n.id]));
      ref.invalidate(unreadCountsProvider);
    } on AppError {
      if (before != null) state = AsyncData(before);
      rethrow;
    }
  }

  /// Deletes everything of the open tab, including what is not loaded yet.
  Future<void> removeAll() async {
    await _repo.delete(_tab.selector);
    state = const AsyncData(NotificationListState(items: []));
    ref.invalidate(unreadCountsProvider);
  }

  void _replace(String id, AppNotification Function(AppNotification) f) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [for (final n in current.items) n.id == id ? f(n) : n],
      ),
    );
  }
}

/// The unread numbers on the tabs and on the bottom bar. Asked again every [notificationsPollInterval] while somebody watches.
final unreadCountsProvider =
    AsyncNotifierProvider<UnreadCountsController, UnreadCounts>(
      UnreadCountsController.new,
      retry: (_, _) => null,
    );

class UnreadCountsController extends AsyncNotifier<UnreadCounts> {
  Timer? _timer;

  @override
  Future<UnreadCounts> build() async {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer.periodic(
      notificationsPollInterval,
      (_) => ref.invalidateSelf(),
    );
    final repo = ref.read(notificationsRepositoryProvider);
    final (total, whatsapp) = await (
      repo.unreadCount(),
      repo.unreadCount(kind: NotificationKind.whatsapp),
    ).wait;
    return UnreadCounts(total: total, whatsapp: whatsapp);
  }
}

/// What the bottom bar badge shows. Zero while loading or when the server cannot be reached.
final unreadNotificationsProvider = Provider<int>(
  (ref) => ref.watch(unreadCountsProvider).value?.total ?? 0,
);
