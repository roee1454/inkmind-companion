import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import '../../../core/row_actions.dart' show RowActions;
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/payment_models.dart';
import '../modals/payment_modals.dart';
import '../state/payments_state.dart';
import '../widgets/payment_states.dart';
import '../widgets/payment_touch.dart';
import '../widgets/payment_widgets.dart';
import 'payments_desk.dart';

/// The payments page: what customers owe and which deposits are still missing, with loading, empty, error and offline
/// states. On a phone a row opens a sheet over the list; from 1024 px wide it opens on a card beside it ([PaymentsDesk]).
class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  // What was typed stays when the page is opened again, so the field has to say it.
  late final _search = TextEditingController(text: ref.read(paymentsQueryProvider));

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _search.clear();
    ref.read(paymentsQueryProvider.notifier).set('');
    ref.read(paymentsMinAmountProvider.notifier).set(null);
  }

  Future<void> _openDeposit(DepositRow d) async {
    final done = await showDepositSheet(context, d);
    if (done == true && mounted) showDepositPaid(context, d);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.ground,
    body: AppMotion.isWide(context)
        ? PaymentsDesk(search: _search, onClearFilters: _clearFilters)
        : _ListPane(search: _search, onClearFilters: _clearFilters, onDebt: (d) => showDebtSheet(context, d), onDeposit: _openDeposit),
  );
}

class _ListPane extends ConsumerWidget {
  const _ListPane({required this.search, required this.onClearFilters, required this.onDebt, required this.onDeposit});

  final TextEditingController search;
  final VoidCallback onClearFilters;
  final ValueChanged<DebtRow> onDebt;
  final ValueChanged<DepositRow> onDeposit;

  Widget _debt(BuildContext context, DebtRow debt) {
    void open() => onDebt(debt);
    return _touch(ValueKey(debt.projectId), DebtActions(context, debt, open: open), DebtTile(debt: debt, onTap: open));
  }

  Widget _deposit(BuildContext context, DepositRow deposit) {
    void open() => onDeposit(deposit);
    return _touch(ValueKey(deposit.appointmentId), DepositActions(context, deposit, receive: open), DepositTile(deposit: deposit, onTap: open));
  }

  Widget _touch(Key key, RowActions actions, Widget row) =>
      AppTouchRow(key: key, left: actions.left, right: actions.right, menu: () => actions.menu, inset: 10, radius: 18, child: row);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(paymentsProvider);
    final state = async.value;
    final tab = ref.watch(paymentsTabProvider);
    final query = ref.watch(paymentsQueryProvider);
    final min = ref.watch(paymentsMinAmountProvider);
    final debts = ref.watch(visibleDebtsProvider);
    final deposits = ref.watch(visibleDepositsProvider);
    final controller = ref.read(paymentsProvider.notifier);
    final reloading = async.isLoading && state != null;
    final filtered = query.trim().isNotEmpty || min != null;

    Widget body;
    if (async.isLoading && state == null) {
      body = const AppLoading();
    } else if (async.hasError && state == null) {
      body = PaymentsFailed(error: async.error, onRetry: controller.retry);
    } else {
      final overview = state!.overview;
      final rowCount = tab == 0 ? debts!.length : deposits!.length;
      final Widget list = rowCount == 0
          ? PaymentsEmpty(tab: tab, filtered: filtered && (tab == 0 ? overview.debts : overview.deposits).isNotEmpty, onClearFilters: onClearFilters)
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: rowCount,
              itemBuilder: (_, i) => tab == 0 ? _debt(context, debts![i]) : _deposit(context, deposits![i]),
            );
      body = Column(
        children: [
          // Nothing open: the page says so, and a sum of zero over it says it again.
          if ((tab == 0 ? overview.debts : overview.deposits).isNotEmpty) PaymentsSummary(overview: overview, tab: tab),
          Expanded(
            child: PullGroup(child: AppRefresh(
              onRefresh: controller.refresh,
              // An empty list still has to be pull-to-refreshable, so it scrolls too.
              child: rowCount == 0 ? LayoutBuilder(builder: (_, box) => SingleChildScrollView(physics: const AlwaysScrollableScrollPhysics(), child: SizedBox(height: box.maxHeight, child: list))) : list,
            )),
          ),
        ],
      );
    }

    return Column(
      children: [
        AppTopBar(
            onBack: moreBack(context),
            title: 'תשלומים',
          notice: isOffline(async) ? const PaymentsOfflineBanner() : null,
          index: tab,
          onChanged: (i) => ref.read(paymentsTabProvider.notifier).set(i),
          tabs: [AppTabData('חובות', count: state?.overview.debts.length), AppTabData('מקדמות', count: state?.overview.deposits.length)],
          search: TopBarSearch(hint: 'חיפוש לפי לקוח, פרויקט או אמן', controller: search, onChanged: (v) => ref.read(paymentsQueryProvider.notifier).set(v)),
          actions: [
            AppIconButton(icon: AppIcons.sliders, onPressed: () => showMinAmountSheet(context), semanticLabel: 'סינון לפי סכום', badge: min != null),
          ],
        ),
        Expanded(child: Opacity(opacity: reloading ? 0.5 : 1, child: UnderTopBar(child: body))),
      ],
    );
  }
}
