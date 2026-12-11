import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../onboarding/widgets/setup_banner.dart';
import '../data/payment_models.dart';
import '../modals/payment_modals.dart';
import '../state/payments_state.dart';
import '../widgets/payment_widgets.dart';
import 'debt_detail.dart';

/// The payments page: what customers owe and which deposits are still missing, with loading, empty, error and offline
/// states. A debt opens the project's money (a sheet on a phone, a pane beside the list from 1024 px wide); a missing
/// deposit opens a sheet to record it as received.
class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _wide => MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  void _clearSearch() {
    _search.clear();
    ref.read(paymentsQueryProvider.notifier).set('');
  }

  void _openDebt(DebtRow d) {
    if (_wide) {
      ref.read(selectedDebtProvider.notifier).set(d.projectId);
    } else {
      showDebtSheet(context, d);
    }
  }

  Future<void> _openDeposit(DepositRow d) async {
    final done = await showDepositSheet(context, d);
    if (done == true && mounted) AppToast.show(context, 'המקדמה של ${d.customerName} סומנה כשולמה');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selectedId = ref.watch(selectedDebtProvider);
    final debts = ref.watch(paymentsProvider).value?.overview.debts ?? const <DebtRow>[];
    DebtRow? selected;
    for (final d in debts) {
      if (d.projectId == selectedId) selected = d;
    }
    final pane = _ListPane(search: _search, onClearSearch: _clearSearch, onDebt: _openDebt, onDeposit: _openDeposit, selectedId: _wide ? selectedId : null);
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: _wide
            ? Row(
                children: [
                  SizedBox(width: 440, child: pane),
                  Container(width: 1, color: c.borderDefault),
                  Expanded(
                    child: selected == null
                        ? Center(child: Text('בחרו חוב כדי לראות את הכספים של הפרויקט', style: AppText.bodySmall.copyWith(color: c.textTertiary)))
                        : DebtDetail(key: ValueKey(selected.projectId), debt: selected, onClose: () => ref.read(selectedDebtProvider.notifier).set(null)),
                  ),
                ],
              )
            : pane,
      ),
    );
  }
}

class _ListPane extends ConsumerWidget {
  const _ListPane({required this.search, required this.onClearSearch, required this.onDebt, required this.onDeposit, required this.selectedId});

  final TextEditingController search;
  final VoidCallback onClearSearch;
  final ValueChanged<DebtRow> onDebt;
  final ValueChanged<DepositRow> onDeposit;
  final String? selectedId;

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
      body = const PaymentsSkeleton();
    } else if (async.hasError && state == null) {
      final network = async.error is AppError && (async.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את התשלומים',
          description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: controller.retry,
        ),
      );
    } else {
      final overview = state!.overview;
      final rowCount = tab == 0 ? debts!.length : deposits!.length;
      final Widget list;
      if (rowCount == 0) {
        list = _EmptyList(tab: tab, nothingAtAll: tab == 0 ? overview.debts.isEmpty : overview.deposits.isEmpty, filtered: filtered, onClearFilters: () {
          onClearSearch();
          ref.read(paymentsMinAmountProvider.notifier).set(null);
        });
      } else {
        list = tab == 0
            ? ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: debts!.length,
                itemBuilder: (_, i) => DebtTile(debt: debts[i], selected: debts[i].projectId == selectedId, onTap: () => onDebt(debts[i])),
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: deposits!.length,
                itemBuilder: (_, i) => DepositTile(deposit: deposits[i], onTap: () => onDeposit(deposits[i])),
              );
      }
      body = Column(
        children: [
          PaymentsSummary(overview: overview, tab: tab, onTab: (i) => ref.read(paymentsTabProvider.notifier).set(i)),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.refresh,
              // An empty list still has to be pull-to-refreshable, so it scrolls too.
              child: rowCount == 0 ? LayoutBuilder(builder: (_, box) => SingleChildScrollView(physics: const AlwaysScrollableScrollPhysics(), child: SizedBox(height: box.maxHeight, child: list))) : list,
            ),
          ),
        ],
      );
    }

    final overview = state?.overview;
    final c = context.colors;
    return Column(
      children: [
        if (state?.offline ?? false) const PaymentsOfflineBanner(),
        SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('תשלומים', style: AppText.titleLarge.copyWith(color: c.textPrimary)),
                      if (overview != null) Text(overview.isEmpty ? 'אין חובות ואין מקדמות פתוחות' : 'מה שעוד צריך להיכנס לקופה', style: AppText.caption.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                const SetupChip(),
                AppIconButton(icon: AppIcons.sliders, onPressed: () => showMinAmountSheet(context), semanticLabel: 'סינון לפי סכום', badge: min != null),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
          child: AppSearchField(hint: 'חיפוש לפי לקוח, פרויקט או אמן', controller: search, onChanged: (v) => ref.read(paymentsQueryProvider.notifier).set(v)),
        ),
        if (overview != null) _TabsBar(overview: overview, tab: tab, onTab: (i) => ref.read(paymentsTabProvider.notifier).set(i)),
        Expanded(child: Opacity(opacity: reloading ? 0.5 : 1, child: body)),
      ],
    );
  }
}

class _TabsBar extends StatelessWidget {
  const _TabsBar({required this.overview, required this.tab, required this.onTab});
  final PaymentsOverview overview;
  final int tab;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) => AppTabs(
    tabs: [AppTabData('חובות', count: overview.debts.length), AppTabData('מקדמות', count: overview.deposits.length)],
    index: tab,
    onChanged: onTab,
  );
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.tab, required this.nothingAtAll, required this.filtered, required this.onClearFilters});
  final int tab;
  final bool nothingAtAll;
  final bool filtered;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    if (!nothingAtAll && filtered) {
      return Center(
        child: AppEmptyState(
          icon: AppIcons.search,
          title: 'לא נמצאו תוצאות',
          description: 'נסו שם אחר, או הורידו את הסינון לפי סכום.',
          actionLabel: 'ניקוי הסינון',
          onAction: onClearFilters,
        ),
      );
    }
    return Center(
      child: tab == 0
          ? const AppEmptyState(icon: AppIcons.wallet, title: 'אין חובות פתוחים', description: 'כשפרויקט יסתיים בלי שהלקוח שילם את כל הסכום, הוא יופיע כאן.')
          : const AppEmptyState(icon: AppIcons.check, title: 'כל המקדמות שולמו', description: 'תורים שביקשתם עליהם מקדמה והיא עוד לא התקבלה יופיעו כאן.'),
    );
  }
}
