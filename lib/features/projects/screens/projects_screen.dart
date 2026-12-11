import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show sourceLabel;
import '../state/projects_state.dart';
import '../widgets/project_widgets.dart';
import 'project_panel.dart';

/// The projects page: the server's leads board as a list. Tabs split projects from customers who never asked to book;
/// chips filter by stage. From 1024 px wide the project opens beside the list instead of on a page of its own.
class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});
  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final _search = TextEditingController();
  bool _searchOpen = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _wide => MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  void _open(String id) {
    if (_wide) {
      ref.read(selectedProjectProvider.notifier).set(id);
    } else {
      context.go('/projects/$id');
    }
  }

  void _clearSearch() {
    _search.clear();
    ref.read(projectQueryProvider.notifier).set('');
  }

  /// The search icon opens the field under the bar; closing it clears what was typed.
  void _toggleSearch() {
    if (_searchOpen) _clearSearch();
    setState(() => _searchOpen = !_searchOpen);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = ref.watch(selectedProjectProvider);
    final pane = _ListPane(search: _search, searchOpen: _searchOpen, onToggleSearch: _toggleSearch, onClearSearch: _clearSearch, onOpen: _open, selectedId: _wide ? selected : null);
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: _wide
          ? SafeArea(
              bottom: false,
              child: Row(
                children: [
                  SizedBox(width: 420, child: pane),
                  Container(width: 1, color: c.borderDefault),
                  Expanded(
                    child: selected == null
                        ? Center(child: Text('בחרו פרויקט כדי לראות את הפרטים שלו', style: AppText.bodySmall.copyWith(color: c.textTertiary)))
                        : ProjectPanel(key: ValueKey(selected), projectId: selected),
                  ),
                ],
              ),
            )
          : pane,
    );
  }
}

class _ListPane extends ConsumerWidget {
  const _ListPane({required this.search, required this.searchOpen, required this.onToggleSearch, required this.onClearSearch, required this.onOpen, required this.selectedId});
  final TextEditingController search;
  final bool searchOpen;
  final VoidCallback onToggleSearch;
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
    final state = board.value;
    final offline = state?.offline ?? false;
    final loading = board.isLoading && state == null;
    final failed = board.hasError && state == null;
    final noData = state != null && state.board.projects.isEmpty && state.board.leads.isEmpty;

    // The states with nothing to show under the search field and the stage chips: they stay on screen, so the way out of
    // an empty search is always one tap away.
    Widget? message;
    Widget? list;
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
          list = SliverList.builder(
            itemCount: leads.length,
            itemBuilder: (_, i) => LeadTile(
              lead: leads[i],
              sourceText: sourceLabel(leads[i].source),
              onTap: () => context.go(leads[i].conversationId == null ? '/customers/${leads[i].customerId}' : '/chats/${leads[i].conversationId}'),
            ),
          );
        }
      } else if (projects!.isEmpty) {
        message = query.isNotEmpty
            ? AppEmptyState(icon: AppIcons.search, title: 'לא נמצאו תוצאות', description: 'נסו פרויקט, לקוח או מקעקע אחרים, או בדקו את האיות.', actionLabel: 'ניקוי החיפוש', onAction: onClearSearch)
            : AppEmptyState(
                icon: AppIcons.filter,
                title: 'אין פרויקטים בשלב "${filter.label}"',
                description: 'נסו מסנן אחר.',
                actionLabel: 'הצגת הכל',
                onAction: () => ref.read(projectFilterProvider.notifier).set(ProjectFilter.all),
              );
      } else {
        list = SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.lg),
          sliver: SliverList.separated(
            itemCount: projects.length,
            separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
            itemBuilder: (_, i) => ProjectCard(project: projects[i], selected: projects[i].projectId == selectedId, onTap: () => onOpen(projects[i].projectId)),
          ),
        );
      }
      // One scroll under the bar; the stage chips stay pinned.
      body = RefreshIndicator(
        onRefresh: ref.read(projectBoardProvider.notifier).refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (tab == 0)
              SliverPersistentHeader(
                pinned: true,
                delegate: _StageChips(
                  selected: filter,
                  onSelected: (f) => ref.read(projectFilterProvider.notifier).set(f),
                  background: c.bgCanvas,
                  line: c.borderDefault,
                ),
              ),
            if (message != null) SliverFillRemaining(hasScrollBody: false, child: Center(child: message)) else ?list,
          ],
        ),
      );
    }

    final showTools = state != null && !noData;
    return Column(
      children: [
        AppTopBar(
          notice: offline
              ? Container(
                  width: double.infinity,
                  color: c.bgWarningSubtle,
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
                  child: Row(
                    children: [
                      Icon(AppIcons.alertCircle, size: 18, color: c.textWarning),
                      const SizedBox(width: Space.md),
                      Expanded(child: Text('אין חיבור. מציגים פרויקטים שמורים.', style: AppText.labelMedium.copyWith(color: c.textWarning))),
                    ],
                  ),
                )
              : null,
          index: tab,
          onChanged: (i) => ref.read(projectsTabProvider.notifier).set(i),
          tabs: [AppTabData('פרויקטים', count: state?.board.projects.length), AppTabData('ללא פרויקט', count: state?.board.leads.length)],
          actions: [
            if (showTools)
              AppIconButton(
                icon: searchOpen ? AppIcons.close : AppIcons.search,
                onPressed: onToggleSearch,
                semanticLabel: searchOpen ? 'סגירת החיפוש' : 'חיפוש',
                badge: !searchOpen && query.isNotEmpty,
              ),
          ],
          below: showTools && searchOpen
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.md),
                  child: AppSearchField(
                    autofocus: true,
                    hint: tab == 0 ? 'חיפוש לפי פרויקט, לקוח או מקעקע' : 'חיפוש לפי שם או טלפון',
                    controller: search,
                    onChanged: (t) => ref.read(projectQueryProvider.notifier).set(t),
                  ),
                )
              : null,
        ),
        Expanded(child: body),
      ],
    );
  }
}

/// The stage filter, pinned under the tabs while the list scrolls beneath it.
class _StageChips extends SliverPersistentHeaderDelegate {
  const _StageChips({required this.selected, required this.onSelected, required this.background, required this.line});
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
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Space.sm),
            child: Center(child: AppChip(label: f.label, selected: f == selected, onSelected: (_) => onSelected(f))),
          ),
      ],
    ),
  );

  @override
  bool shouldRebuild(_StageChips old) => old.selected != selected || old.background != background || old.line != line;
}
