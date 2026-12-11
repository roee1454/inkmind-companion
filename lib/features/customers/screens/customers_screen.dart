import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import '../modals/customer_modals.dart';
import '../../onboarding/widgets/setup_banner.dart';
import '../state/customers_state.dart';
import '../widgets/customer_widgets.dart';
import 'customer_card.dart';

/// The customers page: search, filter chips and the list, with loading, empty, error and offline states.
/// From 1024 px wide the customer's card opens beside the list instead of on a page of its own.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});
  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// The server does the searching, so wait for a pause in typing before asking.
  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) ref.read(customerQueryProvider.notifier).set(text.trim());
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    ref.read(customerQueryProvider.notifier).set('');
  }

  bool get _wide => MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  void _open(String id) {
    if (_wide) {
      ref.read(selectedCustomerProvider.notifier).set(id);
    } else {
      context.go('/customers/$id');
    }
  }

  Future<void> _add() async {
    final saved = await showCustomerFormSheet(context);
    if (saved != null && mounted) _open(saved.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = ref.watch(selectedCustomerProvider);
    final pane = _ListPane(search: _search, onSearch: _onSearch, onClearSearch: _clearSearch, onOpen: _open, onAdd: _add, selectedId: _wide ? selected : null);
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: _wide
            ? Row(
                children: [
                  SizedBox(width: 420, child: pane),
                  Container(width: 1, color: c.borderDefault),
                  Expanded(
                    child: selected == null
                        ? Center(child: Text('בחרו לקוח כדי לראות את הכרטיס שלו', style: AppText.bodySmall.copyWith(color: c.textTertiary)))
                        : CustomerCard(key: ValueKey(selected), customerId: selected),
                  ),
                ],
              )
            : pane,
      ),
    );
  }
}

class _ListPane extends ConsumerWidget {
  const _ListPane({
    required this.search,
    required this.onSearch,
    required this.onClearSearch,
    required this.onOpen,
    required this.onAdd,
    required this.selectedId,
  });

  final TextEditingController search;
  final ValueChanged<String> onSearch;
  final VoidCallback onClearSearch;
  final ValueChanged<String> onOpen;
  final VoidCallback onAdd;
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final list = ref.watch(customerListProvider);
    final visible = ref.watch(visibleCustomersProvider);
    final filter = ref.watch(customerFilterProvider);
    final query = ref.watch(customerQueryProvider);
    final sort = ref.watch(customerSortProvider);
    final offline = list.value?.offline ?? false;
    final reloading = list.isLoading && list.value != null;
    final state = list.value;

    Widget body;
    if (list.isLoading && state == null) {
      body = ListView(physics: const NeverScrollableScrollPhysics(), children: [for (var i = 0; i < 7; i++) const ListRowSkeleton()]);
    } else if (list.hasError && state == null) {
      final network = list.error is AppError && (list.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את הלקוחות',
          description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: ref.read(customerListProvider.notifier).retry,
        ),
      );
    } else if (visible!.isEmpty && !(state?.hasMore ?? false)) {
      if (query.isNotEmpty) {
        body = Center(
          child: AppEmptyState(
            icon: AppIcons.search,
            title: 'לא נמצאו תוצאות',
            description: 'נסו שם, טלפון או אימייל אחרים, או בדקו את האיות.',
            actionLabel: 'ניקוי החיפוש',
            onAction: onClearSearch,
          ),
        );
      } else if (filter != CustomerFilter.all) {
        body = Center(
          child: AppEmptyState(
            icon: AppIcons.filter,
            title: filter == CustomerFilter.vip ? 'אין לקוחות VIP' : lifecycleEmptyTitle(filter.lifecycle!),
            description: 'נסו מסנן אחר.',
            actionLabel: 'הצגת הכל',
            onAction: () => ref.read(customerFilterProvider.notifier).set(CustomerFilter.all),
          ),
        );
      } else {
        body = Center(
          child: AppEmptyState(
            icon: AppIcons.users,
            title: 'עדיין אין לקוחות',
            description: 'לקוחות חדשים יופיעו כאן כשיכתבו בוואטסאפ, או שאפשר להוסיף לקוח ידנית.',
            actionLabel: 'הוספת לקוח',
            onAction: onAdd,
          ),
        );
      }
    } else {
      final more = state?.hasMore ?? false;
      body = RefreshIndicator(
        onRefresh: ref.read(customerListProvider.notifier).refresh,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: visible.length + (more ? 1 : 0),
          itemBuilder: (_, i) {
            if (i == visible.length) {
              return LoadMoreFooter(failed: state!.moreFailed, onLoad: ref.read(customerListProvider.notifier).loadMore);
            }
            final customer = visible[i];
            return CustomerRow(customer: customer, selected: customer.id == selectedId, onTap: () => onOpen(customer.id));
          },
        ),
      );
    }

    final count = state == null
        ? null
        : filter == CustomerFilter.all
        ? '${state.items.length}${state.hasMore ? '+' : ''} לקוחות'
        : '${visible?.length ?? 0} מתוך ${state.items.length}${state.hasMore ? '+' : ''}';

    return Column(
      children: [
        if (offline)
          Container(
            width: double.infinity,
            color: c.bgWarningSubtle,
            padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
            child: Row(
              children: [
                Icon(AppIcons.alertCircle, size: 18, color: c.textWarning),
                const SizedBox(width: Space.md),
                Text('אין חיבור. מציגים לקוחות שמורים.', style: AppText.labelMedium.copyWith(color: c.textWarning)),
              ],
            ),
          ),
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
                      Text('לקוחות', style: AppText.titleLarge.copyWith(color: c.textPrimary)),
                      if (count != null) Text(count, style: AppText.caption.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                const SetupChip(),
                AppIconButton(icon: Icons.swap_vert_rounded, onPressed: () => showCustomerSortSheet(context, ref), semanticLabel: 'מיון', badge: sort != CustomerSort.recent),
                const SizedBox(width: Space.sm),
                AppIconButton(icon: AppIcons.plus, onPressed: onAdd, semanticLabel: 'לקוח חדש'),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: AppSearchField(hint: 'חיפוש לפי שם, טלפון או אימייל', controller: search, onChanged: onSearch),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            children: [
              for (final f in CustomerFilter.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: Space.sm),
                  child: Center(child: AppChip(label: f.label, selected: f == filter, onSelected: (_) => ref.read(customerFilterProvider.notifier).set(f))),
                ),
            ],
          ),
        ),
        Expanded(child: Opacity(opacity: reloading ? 0.5 : 1, child: body)),
      ],
    );
  }
}
