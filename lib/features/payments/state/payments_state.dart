import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../data/payment_models.dart';
import '../data/payments_repository.dart';
import '../logic/payment_format.dart';

/// The two lists of the page: 0 is the debts, 1 the deposits that were not paid.
class PaymentsTab extends Notifier<int> {
  @override
  int build() => 0;
  void set(int i) => state = i;
}

class PaymentsQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

/// Hides amounts below this many shekels, from the filter sheet. Null shows everything.
class PaymentsMinAmount extends Notifier<int?> {
  @override
  int? build() => null;
  void set(int? v) => state = (v == null || v <= 0) ? null : v;
}

/// On a wide screen a row opens beside its list; this is the one that is open.
class SelectedRow extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

final paymentsTabProvider = NotifierProvider<PaymentsTab, int>(PaymentsTab.new);
final paymentsQueryProvider = NotifierProvider<PaymentsQuery, String>(PaymentsQuery.new);
final paymentsMinAmountProvider = NotifierProvider<PaymentsMinAmount, int?>(PaymentsMinAmount.new);
/// The project of the open debt.
final selectedDebtProvider = NotifierProvider<SelectedRow, String?>(SelectedRow.new);

/// The appointment of the open deposit.
final selectedDepositProvider = NotifierProvider<SelectedRow, String?>(SelectedRow.new);

/// The page as last loaded. [offline] means the last refresh failed and this is what was kept from before.
class PaymentsState {
  const PaymentsState({required this.overview, this.offline = false});
  final PaymentsOverview overview;
  final bool offline;
}

// A failed first load shows its own retry button, so Riverpod must not keep retrying behind it.
final paymentsProvider = AsyncNotifierProvider<PaymentsController, PaymentsState>(PaymentsController.new, retry: (_, _) => null);

class PaymentsController extends AsyncNotifier<PaymentsState> {
  PaymentsRepository get _repo => ref.read(paymentsRepositoryProvider);

  @override
  Future<PaymentsState> build() async => PaymentsState(overview: await _repo.overview());

  /// Reloads without blanking the lists; a failure keeps what is shown and marks it offline.
  Future<void> refresh() async {
    final previous = state.value;
    try {
      state = AsyncData(PaymentsState(overview: await _repo.overview()));
    } on AppError catch (e) {
      if (previous == null) {
        state = AsyncError(e, StackTrace.current);
      } else if (e.code == AppError.network.code || (e.status ?? 0) >= 500) {
        state = AsyncData(PaymentsState(overview: previous.overview, offline: true));
      }
    }
  }

  /// Retry after a failed first load.
  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future.catchError((_) => const PaymentsState(overview: PaymentsOverview.empty));
  }

  /// Records the deposit as received. Throws an [AppError] for the sheet to show; on success the row leaves the list at once.
  Future<void> markDepositPaid(DepositRow deposit, {int? amount}) async {
    await _repo.markDepositPaid(deposit.appointmentId, amount: amount == deposit.amount ? null : amount);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        PaymentsState(
          overview: PaymentsOverview(debts: current.overview.debts, deposits: [for (final d in current.overview.deposits) if (d.appointmentId != deposit.appointmentId) d]),
          offline: current.offline,
        ),
      );
    }
    await refresh();
  }
}

/// The debts after the search and the minimum amount. Null while loading.
final visibleDebtsProvider = Provider<List<DebtRow>?>((ref) {
  final state = ref.watch(paymentsProvider).value;
  if (state == null) return null;
  final query = ref.watch(paymentsQueryProvider);
  final min = ref.watch(paymentsMinAmountProvider) ?? 0;
  return [
    for (final d in state.overview.debts)
      if (d.due >= min && matchesQuery(query, [d.customerName, d.title, d.staffName], phone: d.customerPhone)) d,
  ];
});

/// The deposits after the search and the minimum amount. Null while loading.
final visibleDepositsProvider = Provider<List<DepositRow>?>((ref) {
  final state = ref.watch(paymentsProvider).value;
  if (state == null) return null;
  final query = ref.watch(paymentsQueryProvider);
  final min = ref.watch(paymentsMinAmountProvider) ?? 0;
  return [
    for (final d in state.overview.deposits)
      if (d.amount >= min && matchesQuery(query, [d.customerName, d.style, d.staffName], phone: d.customerPhone)) d,
  ];
});
