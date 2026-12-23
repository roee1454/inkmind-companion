import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../onboarding/widgets/setup_strip.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/app_links.dart';
import '../../../core/routing/list_offset.dart';
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show sourceLabel;
import '../../parked_questions/state/parked_questions_state.dart' show customersWithQuestionsProvider;
import '../modals/project_modals.dart' show showCloseSession;
import '../state/projects_state.dart';
import '../widgets/project_widgets.dart';
import 'project_panel.dart';

/// The projects page: the server's leads board as a list. Tabs split projects from customers who never asked to book;
/// chips filter by stage. From 1024 px wide the project opens beside the list instead of on a page of its own.
class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key, this.selectedId});

  /// The project the address names (`/projects/<id>`), open beside the list on a computer. Without one the page shows
  /// the project opened last, or the first in the list.
  final String? selectedId;
  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  // The other copy of the page starts with the search already typed.
  late final _search = TextEditingController(text: ref.read(projectQueryProvider));
  late final _offset = ref.read(listOffsetProvider(Paths.projects));
  late final ScrollController _scroll = ScrollController(initialScrollOffset: _offset.value)..addListener(() => _offset.value = _scroll.offset);

  @override
  void initState() {
    super.initState();
    _remember();
  }

  @override
  void didUpdateWidget(ProjectsScreen old) {
    super.didUpdateWidget(old);
    if (widget.selectedId != old.selectedId) _remember();
  }

  /// The project of the address is also the one the bare page (`/projects`) shows when it is opened next.
  void _remember() {
    final id = widget.selectedId;
    if (id == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(selectedProjectProvider.notifier).set(id);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  bool get _wide => MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  /// On a computer the first project opens by itself, once, so the page never starts half empty.
  bool _autoPicked = false;
  void _autoPick(String? selected, String? first) {
    if (!_wide || selected != null || first == null || _autoPicked) return;
    _autoPicked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(selectedProjectProvider) == null) ref.read(selectedProjectProvider.notifier).set(first);
    });
  }

  void _open(String id) {
    final router = GoRouter.maybeOf(context);
    if (_wide) {
      ref.read(selectedProjectProvider.notifier).set(id);
      // The address follows the project shown, so a reload, a copied link and the browser's back all find it.
      router?.go(AppLinks.projectPath(id));
    } else {
      router?.push(AppLinks.projectPath(id));
    }
  }

  void _clearSearch() {
    _search.clear();
    ref.read(projectQueryProvider.notifier).set('');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = widget.selectedId ?? ref.watch(selectedProjectProvider);
    _autoPick(selected, ref.watch(visibleProjectsProvider)?.firstOrNull?.projectId);
    final pane = _ListPane(search: _search, scroll: _scroll, onClearSearch: _clearSearch, onOpen: _open, selectedId: _wide ? selected : null);
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: _wide
          ? SafeArea(
              bottom: false,
              child: MasterDetail(
                list: pane,
                listWidth: 420,
                emptyIcon: AppIcons.folder,
                emptyText: 'בחרו פרויקט כדי לראות את הפרטים שלו',
                detail: selected == null ? null : ProjectPanel(key: ValueKey(selected), projectId: selected),
              ),
            )
          : pane,
    );
  }
}

class _ListPane extends ConsumerWidget {
  const _ListPane({required this.search, required this.scroll, required this.onClearSearch, required this.onOpen, required this.selectedId});

  /// Around the cards of the list.
  static const _cardsPadding = EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.lg);
  final TextEditingController search;
  final ScrollController scroll;
  final VoidCallback onClearSearch;
  final ValueChanged<String> onOpen;
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final board = ref.watch(projectBoardProvider);
    final projects = ref.watch(visibleProjectsProvider);
    final leads = ref.watch(visibleLeadsProvider);
    final filter = ref.watch(projectFilterProvider);
    final query = ref.watch(projectQueryProvider);
    final tab = ref.watch(projectsTabProvider);
    final awaiting = ref.watch(awaitingCloseCountProvider);
    final asking = ref.watch(customersWithQuestionsProvider);
    final state = board.value;
    final offline = state?.offline ?? false;
    final loading = board.isLoading && state == null;
    final failed = board.hasError && state == null;
    final noData = state != null && state.board.projects.isEmpty && state.board.leads.isEmpty;

    // The states with nothing to show under the search field and the stage chips: they stay on screen, so the way out of
    // an empty search is always one tap away.
    Widget? message;
    Widget? list;
    // One row of the list that is shown (a project's card, or a customer who never asked to book).
    Widget Function(int index)? row;
    Widget body;
    if (loading) {
      body = ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.lg),
        children: [for (var i = 0; i < 4; i++) const Padding(padding: EdgeInsets.only(bottom: Space.sm), child: ProjectCardSkeleton())],
      );
    } else if (failed) {
      final network = board.error is AppError && (board.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את הפרויקטים',
          description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: ref.read(projectBoardProvider.notifier).retry,
        ),
      );
    } else if (noData) {
      body = const Center(
        child: AppEmptyState(icon: AppIcons.folder, title: 'אין פרויקטים עדיין', description: 'פרויקט נפתח אוטומטית כשלקוח מבקש לקבוע תור. הוא יופיע כאן.'),
      );
    } else {
      if (tab == 1) {
        if (leads!.isEmpty) {
          message = query.isNotEmpty
              ? AppEmptyState(icon: AppIcons.search, title: 'לא נמצאו תוצאות', description: 'נסו שם או טלפון אחרים, או בדקו את האיות.', actionLabel: 'ניקוי החיפוש', onAction: onClearSearch)
              : const AppEmptyState(icon: AppIcons.users, title: 'אין פניות ללא פרויקט', description: 'לקוחות ששוחחו עם הבוט ולא ביקשו לקבוע תור יופיעו כאן.');
        } else {
          row = (i) => LeadTile(
            lead: leads[i],
            sourceText: sourceLabel(leads[i].source),
            onTap: () => leads[i].conversationId == null ? AppLinks.customer(context, leads[i].customerId) : AppLinks.chat(context, leads[i].conversationId!),
          );
          list = SliverList.builder(itemCount: leads.length, itemBuilder: (_, i) => row!(i));
        }
      } else if (projects!.isEmpty) {
        message = query.isNotEmpty
            ? AppEmptyState(icon: AppIcons.search, title: 'לא נמצאו תוצאות', description: 'נסו פרויקט, לקוח או מקעקע אחרים, או בדקו את האיות.', actionLabel: 'ניקוי החיפוש', onAction: onClearSearch)
            : filter == ProjectFilter.awaitingClose
            ? AppEmptyState(
                icon: AppIcons.check,
                title: 'אין סשנים שממתינים לסגירה',
                description: 'כל מה שהתחיל נסגר.',
                actionLabel: 'הצגת הכל',
                onAction: () => ref.read(projectFilterProvider.notifier).set(ProjectFilter.all),
              )
            : AppEmptyState(
                icon: AppIcons.filter,
                title: 'אין פרויקטים בשלב "${filter.label}"',
                description: 'נסו מסנן אחר.',
                actionLabel: 'הצגת הכל',
                onAction: () => ref.read(projectFilterProvider.notifier).set(ProjectFilter.all),
              );
      } else {
        row = (i) {
          final p = projects[i];
          final waiting = p.awaitingClose;
          // A right click on a computer.
          return AppContextMenu(
            entries: [
              AppMenuEntry(label: 'פתיחת הפרויקט', icon: AppIcons.folder, onSelected: () => onOpen(p.projectId)),
              if (waiting != null) AppMenuEntry(label: 'סגירת סשן', icon: AppIcons.check, onSelected: () => showCloseSession(context, waiting.appointmentId)),
              AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: () => context.go('/customers/${p.customerId}')),
            ],
            child: ProjectCard(
              project: p,
              questionWaiting: asking.contains(p.customerId),
              selected: p.projectId == selectedId,
              onTap: () => onOpen(p.projectId),
              onCloseSession: waiting == null ? null : () => showCloseSession(context, waiting.appointmentId),
            ),
          );
        };
        list = SliverPadding(
          padding: _cardsPadding,
          sliver: SliverList.separated(
            itemCount: projects.length,
            separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
            itemBuilder: (_, i) => row!(i),
          ),
        );
      }
      // A mouse cannot swipe a row of chips sideways, and the computer shows no chips: the stage is one dropdown, with
      // "waiting to be closed" in it while sessions wait.
      final stages = Padding(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.sm),
        child: AppDropdown<ProjectFilter>(
          value: filter,
          options: [
            for (final f in ProjectFilter.values)
              if (f != ProjectFilter.awaitingClose || awaiting > 0 || filter == f)
                (switch (f) {
                  ProjectFilter.all => 'כל השלבים',
                  ProjectFilter.awaitingClose => '${f.label} ($awaiting)',
                  _ => f.label,
                }, f),
          ],
          onChanged: (f) => ref.read(projectFilterProvider.notifier).set(f ?? ProjectFilter.all),
        ),
      );
      final wide = AppMotion.isWide(context);
      if (wide && row != null) {
        // On a computer the list is cut into pages that fit the window, under the stage dropdown.
        body = tab == 1
            ? PagedList(
                key: const ValueKey('leads'),
                count: leads!.length,
                extent: 61,
                keyOf: (i) => leads[i].customerId,
                resetKey: query,
                itemBuilder: (_, i) => row!(i),
              )
            : PagedList(
                key: const ValueKey('projects'),
                count: projects!.length,
                extent: 96,
                gap: Space.sm,
                padding: _cardsPadding,
                keyOf: (i) => projects[i].projectId,
                resetKey: (query, filter),
                position: ref.read(listOffsetProvider(Paths.projects)).page,
                header: stages,
                itemBuilder: (_, i) => row!(i),
              );
      } else {
        // One scroll under the bar; the stage chips stay pinned.
        body = AppRefresh(
          onRefresh: ref.read(projectBoardProvider.notifier).refresh,
          child: CustomScrollView(
            controller: scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (tab == 0 && wide)
                SliverToBoxAdapter(child: stages)
              else if (tab == 0)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StageChips(
                    awaiting: awaiting,
                    selected: filter,
                    onSelected: (f) => ref.read(projectFilterProvider.notifier).set(f),
                    background: c.bgCanvas,
                    line: c.borderDefault,
                  ),
                ),
              if (message != null) SliverFillRemaining(hasScrollBody: false, child: Center(child: message)) else ?list,
              // The end of the list clears what floats over the page (the navigation island).
              SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
            ],
          ),
        );
      }
    }

    final showTools = state != null && !noData;
    return Column(
      children: [
        AppTopBar(
            onBack: moreBack(context),
            title: 'פרויקטים',
          notice: offline
              ? Container(
                  width: double.infinity,
                  color: c.bgWarningSubtle,
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
                  child: Row(
                    children: [
                      AppGlyphIcon(AppIcons.alertCircle, size: 18, color: c.textWarning),
                      const SizedBox(width: Space.md),
                      Expanded(child: Text('אין חיבור. מציגים פרויקטים שמורים.', style: AppText.labelMedium.copyWith(color: c.textWarning))),
                    ],
                  ),
                )
              : null,
          index: tab,
          onChanged: (i) => ref.read(projectsTabProvider.notifier).set(i),
          tabs: [AppTabData('פרויקטים', count: state?.board.projects.length), AppTabData('ללא פרויקט', count: state?.board.leads.length)],
          search: showTools
              ? TopBarSearch(hint: tab == 0 ? 'חיפוש לפי פרויקט, לקוח או מקעקע' : 'חיפוש לפי שם או טלפון', controller: search, onChanged: (t) => ref.read(projectQueryProvider.notifier).set(t))
              : null,
        ),
        // Under the bar, not in it: the setup is about the studio, not this page.
        const StudioSetupStrip(),
        Expanded(child: UnderTopBar(child: body)),
      ],
    );
  }
}

/// The stage filter, pinned under the tabs while the list scrolls beneath it.
class _StageChips extends SliverPersistentHeaderDelegate {
  const _StageChips({required this.awaiting, required this.selected, required this.onSelected, required this.background, required this.line});

  /// Sessions waiting to be closed: their chip shows only while there are some (or while it is the chosen one).
  final int awaiting;
  final ProjectFilter selected;
  final ValueChanged<ProjectFilter> onSelected;
  final Color background;
  final Color line;

  static const double _height = 56;

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => Container(
    decoration: BoxDecoration(
      color: background,
      border: Border(bottom: BorderSide(color: overlapsContent ? line : background)),
    ),
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      children: [
        for (final f in ProjectFilter.values)
          if (f != ProjectFilter.awaitingClose || awaiting > 0 || selected == f)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: Space.sm),
              child: Center(child: AppChip(label: f == ProjectFilter.awaitingClose ? '${f.label} ($awaiting)' : f.label, selected: f == selected, onSelected: (_) => onSelected(f))),
            ),
      ],
    ),
  );

  @override
  bool shouldRebuild(_StageChips old) => old.awaiting != awaiting || old.selected != selected || old.background != background || old.line != line;
}
