import 'dart:async';

import '../../../core/routing/back_navigation.dart' show moreBack;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/app_links.dart';
import '../../../core/routing/list_offset.dart';
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import '../modals/blacklist_modals.dart';
import '../modals/customer_modals.dart';
import '../state/customers_state.dart';
import '../widgets/blacklist_widgets.dart';
import '../widgets/customer_widgets.dart';
import 'customer_card.dart';
import 'customer_record.dart' show CustomerRecordSkeleton;

/// The customers page: search, filter chips (two quiet dropdowns on a computer) and the list, with loading, empty, error and
/// offline states. From 1024 px wide the customer opens beside the list instead of on a page of its own.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key, this.selectedId});

  /// The customer the address names (`/customers/<id>`), open beside the list on a computer. Without one the page shows
  /// the customer opened last, or the first in the list.
  final String? selectedId;
  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  // The other copy of the page starts with the search already typed.
  late final _search = TextEditingController(text: ref.read(customerQueryProvider));
  late final _offset = ref.read(listOffsetProvider(Paths.customers));
  late final ScrollController _scroll = ScrollController(initialScrollOffset: _offset.value)..addListener(() => _offset.value = _scroll.offset);
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _remember();
  }

  @override
  void didUpdateWidget(CustomersScreen old) {
    super.didUpdateWidget(old);
    if (widget.selectedId != old.selectedId) _remember();
  }

  /// The customer of the address is also the one the bare page (`/customers`) shows when it is opened next.
  void _remember() {
    final id = widget.selectedId;
    if (id == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(selectedCustomerProvider.notifier).set(id);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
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

  /// On a computer the first customer opens by itself, once, so the page never starts half empty.
  bool _autoPicked = false;
  void _autoPick(String? selected, String? first) {
    if (!_wide || selected != null || first == null || _autoPicked) return;
    _autoPicked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(selectedCustomerProvider) == null) ref.read(selectedCustomerProvider.notifier).set(first);
    });
  }

  void _open(String id) {
    final router = GoRouter.maybeOf(context);
    if (_wide) {
      ref.read(selectedCustomerProvider.notifier).set(id);
      // The address follows the customer shown, so a reload, a copied link and the browser's back all find them.
      router?.go(AppLinks.customerPath(id));
    } else {
      router?.push(AppLinks.customerPath(id));
    }
  }

  Future<void> _add() async {
    final saved = await showCustomerFormSheet(context);
    if (saved != null && mounted) _open(saved.id);
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selectedId ?? ref.watch(selectedCustomerProvider);
    _autoPick(selected, ref.watch(visibleCustomersProvider)?.firstOrNull?.id);
    final pane = _ListPane(search: _search, scroll: _scroll, onSearch: _onSearch, onClearSearch: _clearSearch, onOpen: _open, onAdd: _add, selectedId: _wide ? selected : null, arrivedAt: widget.selectedId);
    return Scaffold(
      backgroundColor: context.ground,
      body: _wide ? SafeArea(bottom: false, child: _desk(context, pane, selected)) : pane,
    );
  }

  Widget _desk(BuildContext context, Widget pane, String? selected) {
    // A studio without customers yet: one card, because there is nothing to open beside it.
    if (ref.watch(_noCustomersProvider) && widget.selectedId == null) return Padding(padding: DeskSizes.page(context), child: AppCard.pane(child: pane));
    final list = ref.watch(customerListProvider);
    return MasterDetail(
      list: pane,
      emptyIcon: AppIcons.users,
      emptyText: 'בחרו לקוח',
      emptyDescription: 'הכרטיס שלו ייפתח כאן.',
      detail: selected != null
          ? CustomerCard(key: ValueKey(selected), customerId: selected)
          : list.isLoading && !list.hasValue && !list.hasError
          ? const CustomerRecordSkeleton()
          : null,
    );
  }
}

/// Loaded without a search, and the studio has no customer at all.
final _noCustomersProvider = Provider<bool>((ref) {
  final state = ref.watch(customerListProvider).value;
  return state != null && state.items.isEmpty && !state.hasMore && state.query.isEmpty && ref.watch(customerQueryProvider).isEmpty;
});

class _ListPane extends ConsumerWidget {
  const _ListPane({
    required this.search,
    required this.scroll,
    required this.onSearch,
    required this.onClearSearch,
    required this.onOpen,
    required this.onAdd,
    required this.selectedId,
    required this.arrivedAt,
  });

  final TextEditingController search;
  final ScrollController scroll;
  final ValueChanged<String> onSearch;
  final VoidCallback onClearSearch;
  final ValueChanged<String> onOpen;
  final VoidCallback onAdd;
  final String? selectedId;

  /// The customer the address names: a computer's list turns to their page.
  final String? arrivedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final wide = AppMotion.isWide(context);
    final list = ref.watch(customerListProvider);
    final visible = ref.watch(visibleCustomersProvider);
    final filter = ref.watch(customerFilterProvider);
    final query = ref.watch(customerQueryProvider);
    final sort = ref.watch(customerSortProvider);
    final offline = list.value?.offline ?? false;
    final reloading = list.isLoading && list.value != null;
    // The blacklist tab shows its own list, whole: the pages of the customers list do not matter there.
    final onBlacklist = filter == CustomerFilter.blacklisted;
    final marks = ref.watch(blacklistProvider);
    final state = list.value;

    Widget body;
    if (onBlacklist && visible == null && marks.hasError) {
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את רשימת המושחרים',
          description: 'יש בעיה בחיבור לשרת. נסו שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: () => ref.invalidate(blacklistProvider),
        ),
      );
    } else if (list.hasError && state == null && !onBlacklist) {
      final network = list.error is AppError && (list.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את הלקוחות',
          description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
          tells: network,
          actionLabel: 'ניסיון חוזר',
          onAction: ref.read(customerListProvider.notifier).retry,
        ),
      );
    } else if (visible == null || (list.isLoading && state == null && !onBlacklist)) {
      body = ListView(physics: const NeverScrollableScrollPhysics(), children: [for (var i = 0; i < (wide ? 10 : 7); i++) const ListRowSkeleton()]);
    } else if (visible.isEmpty && (onBlacklist || !(state?.hasMore ?? false))) {
      if (onBlacklist && query.isEmpty) {
        body = Center(
          child: AppEmptyState(
            icon: AppIcons.warning,
            title: 'אין לקוחות מושחרים',
            description: 'לקוח שהבריז, קילל או היה לא נעים אפשר לסמן מכרטיס הלקוח או מהשיחה. הוא ימשיך לקבל שירות, והצוות יראה אזהרה.',
            actionLabel: 'הצגת כל הלקוחות',
            onAction: () => ref.read(customerFilterProvider.notifier).set(CustomerFilter.all),
          ),
        );
      } else if (query.isNotEmpty) {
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
            primary: true,
          ),
        );
      }
    } else {
      final more = !onBlacklist && (state?.hasMore ?? false);
      final loadMore = ref.read(customerListProvider.notifier).loadMore;
      Widget row(int i) {
        final customer = visible[i];
        final chatId = customer.chatId;
        final mark = customer.blacklist;
        // A right click on a computer: the row's main actions without opening the card first.
        return AppContextMenu(
          entries: [
            AppMenuEntry(label: 'פתיחת הכרטיס', icon: AppIcons.user, onSelected: () => onOpen(customer.id)),
            if (chatId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: () => AppLinks.chat(context, chatId)),
            AppMenuEntry(label: 'עריכה', icon: AppIcons.edit, onSelected: () => showCustomerFormSheet(context, customer: customer)),
            AppMenuEntry(label: 'העתקת הטלפון', icon: AppIcons.copy, onSelected: () => copyText(context, phoneDisplay(customer.phone), done: 'הטלפון הועתק')),
            if (mark == null)
              AppMenuEntry(label: 'סימון כלקוח מושחר', icon: AppIcons.warning, danger: true, onSelected: () => showBlacklistSheet(context, customerId: customer.id))
            else
              AppMenuEntry(
                label: 'הסרה מרשימת המושחרים',
                icon: AppIcons.warning,
                onSelected: () => confirmUnblacklist(context, ref, customerId: customer.id, customerName: customer.displayName),
              ),
          ],
          child: onBlacklist && mark != null
              ? BlacklistedCustomerRow(customer: customer, mark: mark, selected: customer.id == selectedId, onTap: () => onOpen(customer.id))
              : CustomerRow(customer: customer, selected: customer.id == selectedId, onTap: () => onOpen(customer.id)),
        );
      }

      // The marked customers are few and their rows are as tall as their notes, so that list is never cut into pages.
      body = wide && !onBlacklist
          // On a computer the list is cut into pages that fit the window; the next rows are asked for as a page reaches
          // the last loaded one.
          ? PagedList(
              count: visible.length,
              extent: 61,
              keyOf: (i) => visible[i].id,
              resetKey: (query, sort, filter),
              position: ref.read(listOffsetProvider(Paths.customers)).page,
              reveal: arrivedAt,
              // The filter is applied here to what was loaded, so a load can add no row: the footer is rebuilt (and asks
              // again) for every batch that arrives.
              more: more ? LoadMoreFooter(key: ValueKey(state!.items.length), failed: state.moreFailed, onLoad: loadMore) : null,
              itemBuilder: (_, i) => row(i),
            )
          : AppRefresh(
              onRefresh: onBlacklist ? () async => ref.invalidate(blacklistProvider) : ref.read(customerListProvider.notifier).refresh,
              child: ListView.builder(
                controller: scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: visible.length + (more ? 1 : 0),
                itemBuilder: (_, i) => i == visible.length ? LoadMoreFooter(failed: state!.moreFailed, onLoad: loadMore) : row(i),
              ),
            );
    }

    final content = Expanded(child: Opacity(opacity: reloading ? 0.5 : 1, child: UnderTopBar(child: body)));
    if (wide) return Column(children: [_deskBar(context, ref), content]);
    return Column(
      children: [
        AppTopBar(
            onBack: moreBack(context),
            title: 'לקוחות',
          notice: offline
              ? Container(
                  width: double.infinity,
                  color: c.bgWarningSubtle,
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
                  child: Row(
                    children: [
                      AppGlyphIcon(AppIcons.alertCircle, size: 18, color: c.textWarning),
                      const SizedBox(width: Space.md),
                      Text('אין חיבור. מציגים לקוחות שמורים.', style: AppText.labelMedium.copyWith(color: c.textWarning)),
                    ],
                  ),
                )
              : null,
          index: filter.index,
          onChanged: (i) => ref.read(customerFilterProvider.notifier).set(CustomerFilter.values[i]),
          tabs: [
            for (final f in CustomerFilter.values)
              // The blacklist tab says how many are on it, so an empty list is not opened to find out.
              AppTabData(f.label, count: f == CustomerFilter.blacklisted && (marks.value?.isNotEmpty ?? false) ? marks.value!.length : null),
          ],
          search: TopBarSearch(hint: 'חיפוש לפי שם, טלפון או אימייל', controller: search, onChanged: onSearch),
          actions: [
            AppIconButton(icon: AppIcons.sort, onPressed: () => showCustomerSortSheet(context, ref), semanticLabel: 'מיון', badge: sort != CustomerSort.recent),
            AppIconButton(icon: AppIcons.plus, onPressed: onAdd, semanticLabel: 'לקוח חדש'),
          ],
        ),
        content,
      ],
    );
  }

  /// The head of the list's card on a computer: the search is always open, and what the list shows and its order stand under
  /// it as words that open a menu.
  Widget _deskBar(BuildContext context, WidgetRef ref) {
    const page = [AppTabData('לקוחות')];
    if (ref.watch(_noCustomersProvider)) return AppTopBar(tabs: page, index: 0, onChanged: (_) {});
    final filter = ref.watch(customerFilterProvider);
    final sort = ref.watch(customerSortProvider);
    final marked = ref.watch(blacklistProvider).value?.length ?? 0;
    final onBlacklist = filter == CustomerFilter.blacklisted;
    final list = ref.watch(customerListProvider);
    // A search or a reload that failed leaves the customers of before on screen.
    final stale = !onBlacklist && list.hasValue && (list.hasError || list.value!.offline);
    // In the narrow card of a small window the two values fill the line by themselves.
    final roomy = MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    return AppTopBar(
      tabs: page,
      index: 0,
      onChanged: (_) {},
      search: TopBarSearch(hint: 'חיפוש לפי שם, טלפון או אימייל', controller: search, onChanged: onSearch, pinned: true),
      actions: [AppIconButton(icon: AppIcons.plus, onPressed: onAdd, semanticLabel: 'לקוח חדש')],
      below: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: Space.sm,
            children: [
              Flexible(
                child: AppMenuPill.quiet(
                  prefix: roomy ? 'סינון' : null,
                  label: filter.label,
                  semanticLabel: 'סינון: ${filter.label}',
                  changed: filter != CustomerFilter.all,
                  entries: [
                    for (final f in CustomerFilter.values)
                      AppMenuEntry(
                        // How many are marked is said before the list is opened, so that an empty one is not opened to find out.
                        label: f == CustomerFilter.blacklisted && marked > 0 ? '${f.label} · $marked' : f.label,
                        checked: f == filter,
                        onSelected: () => ref.read(customerFilterProvider.notifier).set(f),
                      ),
                  ],
                ),
              ),
              // The marked customers always stand newest mark first.
              if (!onBlacklist)
                Flexible(
                  child: AppMenuPill.quiet(
                    prefix: roomy ? 'מיון' : null,
                    label: sort.label,
                    semanticLabel: 'מיון: ${sort.label}',
                    changed: sort != CustomerSort.recent,
                    entries: [
                      for (final s in CustomerSort.values)
                        AppMenuEntry(label: s.label, checked: s == sort, onSelected: () => ref.read(customerSortProvider.notifier).set(s)),
                    ],
                  ),
                ),
            ],
          ),
          if (stale) const AppBanner(message: 'אין חיבור. מציגים לקוחות שמורים.', tone: FeedbackTone.warning),
        ],
      ),
    );
  }
}
