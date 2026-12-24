import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/errors/app_error.dart';
import '../data/customer_models.dart';
import '../data/customers_repository.dart';

/// The list's filter chips. Lifecycle chips filter the loaded customers; VIP keeps the starred ones; the blacklist is
/// its own list from the server, so a blacklisted customer shows there even when the pages loaded so far miss them.
enum CustomerFilter {
  all('הכל'),
  lead('לידים'),
  prospect('פוטנציאליים'),
  client('לקוחות'),
  returning('חוזרים'),
  dormant('רדומים'),
  vip('VIP'),
  blacklisted('מושחרים');

  const CustomerFilter(this.label);
  final String label;

  /// The lifecycle this chip stands for; null for "all" and "VIP".
  Lifecycle? get lifecycle => switch (this) {
    CustomerFilter.lead => Lifecycle.lead,
    CustomerFilter.prospect => Lifecycle.prospect,
    CustomerFilter.client => Lifecycle.client,
    CustomerFilter.returning => Lifecycle.returning,
    CustomerFilter.dormant => Lifecycle.dormant,
    _ => null,
  };

  bool matches(Customer c) => switch (this) {
    CustomerFilter.all => true,
    CustomerFilter.vip => c.isVip,
    CustomerFilter.blacklisted => c.blacklisted,
    _ => c.lifecycle == lifecycle,
  };
}

/// The customers as last loaded. [offline] means the last refresh failed and these are the ones kept from before.
class CustomerListState {
  const CustomerListState({required this.items, this.query = '', this.nextCursor, this.offline = false, this.loadingMore = false, this.moreFailed = false});

  final List<Customer> items;

  /// The search these are the answer to; while the next one loads they are still the last one's.
  final String query;
  final String? nextCursor;
  final bool offline;
  final bool loadingMore;

  /// The last "load more" failed; the footer offers a retry instead of loading again by itself.
  final bool moreFailed;

  bool get hasMore => nextCursor != null;

  CustomerListState copyWith({List<Customer>? items, bool? offline, bool? loadingMore, bool? moreFailed}) => CustomerListState(
    items: items ?? this.items,
    query: query,
    nextCursor: nextCursor,
    offline: offline ?? this.offline,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
  );
}

class CustomerQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

class CustomerSortChoice extends Notifier<CustomerSort> {
  @override
  CustomerSort build() => CustomerSort.recent;
  void set(CustomerSort s) => state = s;
}

class CustomerFilterChoice extends Notifier<CustomerFilter> {
  @override
  CustomerFilter build() => CustomerFilter.all;
  void set(CustomerFilter f) => state = f;
}

/// What the search box sent to the server (the screen waits for a pause in typing first).
final customerQueryProvider = NotifierProvider<CustomerQuery, String>(CustomerQuery.new);
final customerSortProvider = NotifierProvider<CustomerSortChoice, CustomerSort>(CustomerSortChoice.new);
final customerFilterProvider = NotifierProvider<CustomerFilterChoice, CustomerFilter>(CustomerFilterChoice.new);

/// On a wide screen the card opens beside the list; this is the customer it shows.
class SelectedCustomer extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

final selectedCustomerProvider = NotifierProvider<SelectedCustomer, String?>(SelectedCustomer.new);

final customerListProvider = AsyncNotifierProvider<CustomerListController, CustomerListState>(CustomerListController.new);

class CustomerListController extends AsyncNotifier<CustomerListState> {
  CustomersRepository get _repo => ref.read(customersRepositoryProvider);

  /// A new search or sort loads again from the first page; the list on screen stays until the answer arrives.
  @override
  Future<CustomerListState> build() async {
    final query = ref.watch(customerQueryProvider);
    final sort = ref.watch(customerSortProvider);
    final page = await _repo.list(query: query, sort: sort);
    return CustomerListState(items: page.items, query: query, nextCursor: page.nextCursor);
  }

  /// Reloads without blanking the list; a failure keeps what is shown and marks it offline.
  Future<void> refresh() async {
    final previous = state.value;
    try {
      final query = ref.read(customerQueryProvider);
      final page = await _repo.list(query: query, sort: ref.read(customerSortProvider));
      state = AsyncData(CustomerListState(items: page.items, query: query, nextCursor: page.nextCursor));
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
    await future.catchError((_) => const CustomerListState(items: []));
  }

  /// The next page, appended. A failure keeps the list and lets the footer offer a retry.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true, moreFailed: false));
    try {
      final page = await _repo.list(query: ref.read(customerQueryProvider), sort: ref.read(customerSortProvider), cursor: current.nextCursor);
      final seen = {for (final c in current.items) c.id};
      state = AsyncData(
        CustomerListState(items: [...current.items, for (final c in page.items) if (!seen.contains(c.id)) c], query: current.query, nextCursor: page.nextCursor),
      );
    } on AppError {
      state = AsyncData(current.copyWith(loadingMore: false, moreFailed: true));
    }
  }

  /// Adds the customer; throws an [AppError] (`phone_taken`, `validation_failed`...) for the form to show.
  Future<Customer> create(CustomerDraft draft) async {
    final saved = await _repo.create(draft);
    _put(saved, first: true);
    return saved;
  }

  Future<Customer> edit(String id, CustomerDraft draft) async {
    final saved = await _repo.update(id, draft);
    _put(saved);
    ref.invalidate(customerProvider(id));
    return saved;
  }

  /// A customer changed somewhere else (the blacklist): the row on screen follows without a reload.
  void replace(Customer saved) => _put(saved);

  void _put(Customer saved, {bool first = false}) {
    final current = state.value;
    if (current == null) return;
    final exists = current.items.any((c) => c.id == saved.id);
    final items = exists
        ? [for (final c in current.items) c.id == saved.id ? saved : c]
        : first
        ? [saved, ...current.items]
        : current.items;
    state = AsyncData(current.copyWith(items: items));
  }
}

/// The list after the filter chip. Null while loading. The search itself runs on the server, except on the blacklist
/// tab, whose whole list is already here.
final visibleCustomersProvider = Provider<List<Customer>?>((ref) {
  final filter = ref.watch(customerFilterProvider);
  if (filter == CustomerFilter.blacklisted) {
    final marked = ref.watch(blacklistProvider).value;
    if (marked == null) return null;
    final q = ref.watch(customerQueryProvider).trim().toLowerCase();
    final digits = q.replaceAll(RegExp(r'\D'), '');
    bool found(Customer c) =>
        q.isEmpty ||
        (c.name ?? '').toLowerCase().contains(q) ||
        (c.email ?? '').toLowerCase().contains(q) ||
        (digits.isNotEmpty && c.phone.replaceAll(RegExp(r'\D'), '').contains(digits));
    final rows = [for (final c in marked.values) if (found(c)) c];
    // The newest mark first, as the server lists them.
    rows.sort((a, b) => (b.blacklist?.since ?? b.updatedAt).compareTo(a.blacklist?.since ?? a.updatedAt));
    return rows;
  }
  final list = ref.watch(customerListProvider).value;
  if (list == null) return null;
  final marked = ref.watch(blacklistProvider).value ?? const <String, Customer>{};
  // A mark set or cleared a moment ago is newer than the page the list loaded.
  return [for (final c in list.items) if (filter.matches(c)) marked[c.id] ?? c];
});

/// The customers on the studio's blacklist that the signed-in member may see, by id. Every place a customer shows
/// reads the mark from here, so it loads once and follows the live stream like the customers list.
final blacklistProvider = AsyncNotifierProvider<BlacklistController, Map<String, Customer>>(BlacklistController.new);

class BlacklistController extends AsyncNotifier<Map<String, Customer>> {
  CustomersRepository get _repo => ref.read(customersRepositoryProvider);

  @override
  Future<Map<String, Customer>> build() async {
    // Every customer avatar reads this list, also on a screen shown before anyone signed in: nothing to ask for then.
    if (ref.watch(sessionTokensProvider).accessToken == null) return const {};
    return {for (final c in await _repo.blacklisted()) c.id: c};
  }

  /// Puts the customer on the list, or changes the reason and the note. Throws an [AppError] for the sheet to show.
  Future<Customer> mark(String customerId, {required BlacklistReason reason, String? note}) async {
    final saved = await _repo.blacklist(customerId, reason: reason, note: note);
    _apply(saved);
    return saved;
  }

  Future<Customer> clear(String customerId) async {
    final saved = await _repo.unblacklist(customerId);
    _apply(saved);
    return saved;
  }

  void _apply(Customer saved) {
    final loaded = state.value;
    if (loaded == null) {
      // The list was still loading, or failed: it loads again, now with this change in it.
      ref.invalidateSelf();
    } else {
      final marked = {...loaded};
      if (saved.blacklisted) {
        marked[saved.id] = saved;
      } else {
        marked.remove(saved.id);
      }
      state = AsyncData(marked);
    }
    ref.read(customerListProvider.notifier).replace(saved);
    ref.invalidate(customerProvider(saved.id));
  }
}

/// The mark of one customer; null when they are not on the list.
final blacklistOfProvider = Provider.family<CustomerBlacklist?, String>(
  (ref, customerId) => ref.watch(blacklistProvider.select((s) => s.value?[customerId]?.blacklist)),
);

/// One customer, fresh each time a card opens.
final customerProvider = FutureProvider.autoDispose.family<Customer, String>((ref, id) => ref.watch(customersRepositoryProvider).get(id));

/// The card's projects and money.
final customerOverviewProvider = FutureProvider.autoDispose.family<CustomerOverview, String>(
  (ref, id) => ref.watch(customersRepositoryProvider).overview(id),
);
