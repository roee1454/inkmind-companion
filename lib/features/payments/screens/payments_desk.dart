import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/payment_models.dart';
import '../state/payments_state.dart';
import '../widgets/min_amount_filter.dart';
import '../widgets/payment_states.dart';
import '../widgets/payment_widgets.dart';
import '../widgets/totals_switch.dart';
import 'debt_pane.dart';
import 'deposit_pane.dart';

/// The payments page on a computer: a list card, headed by the two totals that switch between debts and missing deposits,
/// and beside it the card of the row that is open.
class PaymentsDesk extends ConsumerStatefulWidget {
  const PaymentsDesk({super.key, required this.search, required this.onClearFilters});

  final TextEditingController search;
  final VoidCallback onClearFilters;

  @override
  ConsumerState<PaymentsDesk> createState() => _PaymentsDeskState();
}

class _PaymentsDeskState extends ConsumerState<PaymentsDesk> {
  /// The lists whose first row was opened by itself. Once for each, so the page never starts half empty, and a deposit
  /// that was just recorded does not open the next customer's form under the mouse.
  final _started = <int>{};

  void _autoPick(int tab, PaymentsOverview overview) {
    final shown = tab == 0
        ? ref.read(visibleDebtsProvider)?.map((d) => d.projectId)
        : ref.read(visibleDepositsProvider)?.map((d) => d.appointmentId);
    final first = shown?.firstOrNull;
    if (first == null || !_started.add(tab)) return;
    final open = tab == 0 ? selectedDebtProvider : selectedDepositProvider;
    final kept = ref.read(open);
    // The row that was open on the last visit stays open while it is still in the list.
    if (tab == 0 ? overview.debts.any((d) => d.projectId == kept) : overview.deposits.any((d) => d.appointmentId == kept)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(open.notifier).set(first);
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = ref.watch(paymentsProvider);
    final overview = page.value?.overview;
    final tab = ref.watch(paymentsTabProvider);
    final list = _DeskList(search: widget.search, onClearFilters: widget.onClearFilters);
    if (overview != null) _autoPick(tab, overview);

    // Nothing to open beside the list: one card.
    final failed = page.hasError && overview == null && !page.isLoading;
    if (failed || (overview != null && (tab == 0 ? overview.debts : overview.deposits).isEmpty)) {
      return Padding(padding: DeskSizes.page(context), child: AppCard.pane(child: list));
    }
    return MasterDetail(
      list: list,
      emptyIcon: tab == 0 ? AppIcons.wallet : AppIcons.deposit,
      emptyText: tab == 0 ? 'בחרו חוב' : 'בחרו מקדמה',
      emptyDescription: tab == 0 ? 'הכספים של הפרויקט ייפתחו כאן.' : 'הפרטים והסימון כשולמה ייפתחו כאן.',
      detail: overview == null
          ? const DebtPaneSkeleton()
          : tab == 0
          ? _debt(overview, ref.watch(selectedDebtProvider))
          : _deposit(overview, ref.watch(selectedDepositProvider)),
    );
  }

  Widget? _debt(PaymentsOverview overview, String? id) {
    final debt = overview.debts.where((d) => d.projectId == id).firstOrNull;
    return debt == null ? null : DebtPane(key: ValueKey(debt.projectId), debt: debt);
  }

  Widget? _deposit(PaymentsOverview overview, String? id) {
    final deposit = overview.deposits.where((d) => d.appointmentId == id).firstOrNull;
    if (deposit == null) return null;
    return DepositPane(
      key: ValueKey(deposit.appointmentId),
      deposit: deposit,
      onPaid: () {
        if (mounted) showDepositPaid(context, deposit);
      },
      onLeftFailure: (message) {
        if (mounted) AppToast.show(context, 'המקדמה של ${deposit.customerName} לא סומנה. $message', tone: FeedbackTone.danger);
      },
    );
  }
}

class _DeskList extends ConsumerWidget {
  const _DeskList({required this.search, required this.onClearFilters});

  final TextEditingController search;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(paymentsProvider);
    final overview = page.value?.overview;
    final failed = page.hasError && overview == null && !page.isLoading;
    final tab = ref.watch(paymentsTabProvider);
    final empty = overview != null && (tab == 0 ? overview.debts : overview.deposits).isEmpty;

    return Column(
      children: [
        AppTopBar(
          title: 'תשלומים',
          tabs: const [AppTabData('תשלומים')],
          index: 0,
          onChanged: (_) {},
          // An empty list has the whole page for its card, and the two totals across it would be far apart.
          maxWidth: empty ? DeskSizes.list(context) : null,
          search: failed
              ? null
              : TopBarSearch(hint: 'חיפוש לפי לקוח, פרויקט או מקעקע', controller: search, onChanged: (v) => ref.read(paymentsQueryProvider.notifier).set(v)),
          actions: [if (!failed) const MinAmountButton()],
          below: failed
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.md,
                  children: [
                    TotalsSwitch(overview: overview, tab: tab, onChanged: (i) => ref.read(paymentsTabProvider.notifier).set(i)),
                    if (isOffline(page)) const AppBanner(message: 'אין חיבור. מציגים תשלומים שמורים.', tone: FeedbackTone.warning),
                  ],
                ),
        ),
        Expanded(
          child: Opacity(
            opacity: page.isLoading && overview != null ? 0.5 : 1,
            child: UnderTopBar(
              child: failed
                  ? PaymentsFailed(error: page.error, onRetry: ref.read(paymentsProvider.notifier).retry)
                  : overview == null
                  ? ListView(physics: const NeverScrollableScrollPhysics(), children: [for (var i = 0; i < 9; i++) const ListRowSkeleton()])
                  : _rows(ref, tab, empty: empty),
            ),
          ),
        ),
      ],
    );
  }

  Widget _rows(WidgetRef ref, int tab, {required bool empty}) {
    final reset = (ref.watch(paymentsQueryProvider), ref.watch(paymentsMinAmountProvider));
    final debts = ref.watch(visibleDebtsProvider)!;
    final deposits = ref.watch(visibleDepositsProvider)!;
    if ((tab == 0 ? debts : deposits).isEmpty) return PaymentsEmpty(tab: tab, filtered: !empty, onClearFilters: onClearFilters);
    final openDebt = ref.watch(selectedDebtProvider);
    final openDeposit = ref.watch(selectedDepositProvider);
    return tab == 0
        ? PagedList(
            key: const ValueKey('debts'),
            count: debts.length,
            extent: 61,
            keyOf: (i) => debts[i].projectId,
            resetKey: reset,
            itemBuilder: (_, i) => DebtTile(
              debt: debts[i],
              selected: debts[i].projectId == openDebt,
              onTap: () => ref.read(selectedDebtProvider.notifier).set(debts[i].projectId),
            ),
          )
        : PagedList(
            key: const ValueKey('deposits'),
            count: deposits.length,
            extent: 61,
            keyOf: (i) => deposits[i].appointmentId,
            resetKey: reset,
            itemBuilder: (_, i) => DepositTile(
              deposit: deposits[i],
              selected: deposits[i].appointmentId == openDeposit,
              onTap: () => ref.read(selectedDepositProvider.notifier).set(deposits[i].appointmentId),
            ),
          );
  }
}
