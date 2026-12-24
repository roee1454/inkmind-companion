import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/app_links.dart';
import '../../../core/routing/route_guard.dart' show Paths;
import '../../onboarding/widgets/setup_card.dart' show SetupPageContext;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/team_format.dart';
import '../sheets/invite_sheets.dart';
import '../sheets/member_sheet.dart';
import '../state/team_state.dart';
import '../widgets/member_row.dart';
import 'member_pane.dart';

/// The studio's team: search, a filter and the list, with loading, empty, error and offline states.
/// Tapping a member opens their details (a sheet on a phone, beside the list on a computer); admins can invite from the
/// header.
class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key, this.memberId});

  /// The member the address names (`/team?member=<id>`): shown beside the list on a computer, in a sheet on a phone.
  final String? memberId;

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  final _search = TextEditingController();

  /// The member open beside the list on a computer. The first one in the list opens by itself, so the page never starts
  /// half empty; a member who leaves the list (filtered out, deleted) hands over to the first one still in it.
  late String? _selected = widget.memberId;

  bool get _wide => MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  @override
  void initState() {
    super.initState();
    _followAddress();
  }

  @override
  void didUpdateWidget(TeamScreen old) {
    super.didUpdateWidget(old);
    if (widget.memberId != old.memberId) {
      _selected = widget.memberId ?? _selected;
      _followAddress();
    }
  }

  /// A phone has no place beside the list, so the member of the address opens the way a tap on their row would.
  void _followAddress() {
    final id = widget.memberId;
    if (id == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_wide) showMemberSheet(context, id);
    });
  }

  void _open(String id) {
    if (_wide) {
      setState(() => _selected = id);
      // The address follows the member shown, so a reload, a copied link and the browser's back all find them.
      GoRouter.maybeOf(context)?.go(AppLinks.memberPath(id));
    } else {
      showMemberSheet(context, id);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final list = ref.watch(teamListProvider);
    final visible = ref.watch(visibleMembersProvider);
    final filter = ref.watch(teamFilterProvider);
    final query = ref.watch(teamQueryProvider);
    final viewer = ref.watch(teamViewerProvider);
    final snapshot = list.value;
    final total = snapshot?.members.length ?? 0;

    // Who is open beside the list on a computer: the one picked while they are still in the list, else the first.
    final shownId = visible == null || visible.isEmpty ? null : (visible.any((m) => m.id == _selected) ? _selected : visible.first.id);

    Widget body;
    if (list.isLoading && snapshot == null) {
      body = ListView(physics: const NeverScrollableScrollPhysics(), children: [for (var i = 0; i < 6; i++) const ListRowSkeleton()]);
    } else if (list.hasError && snapshot == null) {
      final network = list.error is AppError && (list.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את הצוות',
          description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
          tells: network,
          actionLabel: 'ניסיון חוזר',
          onAction: ref.read(teamListProvider.notifier).retry,
        ),
      );
    } else if (visible!.isEmpty) {
      final searching = query.trim().isNotEmpty;
      body = Center(
        child: searching
            ? const AppEmptyState(icon: AppIcons.search, title: 'לא נמצאו תוצאות', description: 'נסו חיפוש אחר או בדקו את האיות.')
            : total == 0
            ? AppEmptyState(
                icon: AppIcons.users,
                title: 'אין עדיין אנשי צוות',
                description: 'הזמינו אמנים ועובדים כדי שיעבדו עם השיחות והיומן.',
                actionLabel: viewer.isAdmin ? 'הזמנת איש צוות' : null,
                onAction: viewer.isAdmin ? () => showInviteSheet(context) : null,
              )
            : AppEmptyState(
                icon: AppIcons.users,
                title: 'אין אנשי צוות במסנן הזה',
                description: 'נסו מסנן אחר.',
                actionLabel: 'הצגת הכל',
                onAction: () => ref.read(teamFilterProvider.notifier).set(TeamFilter.all),
              ),
      );
    } else {
      body = AppRefresh(
        onRefresh: ref.read(teamListProvider.notifier).refresh,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: visible.length,
          itemBuilder: (_, i) => MemberRow(
            member: visible[i],
            isMe: visible[i].id == viewer.id,
            showDivider: i < visible.length - 1,
            selected: _wide && visible[i].id == shownId,
            onTap: () => _open(visible[i].id),
          ),
        ),
      );
    }

    if (_wide) return Scaffold(backgroundColor: context.ground, body: _desk(context, body, shownId));
    final pane = Column(
      children: [
        AppTopBar(
          onBack: moreBack(context),
          title: 'צוות',
          maxWidth: 720,
          notice: (snapshot?.offline ?? false)
              ? Container(
                  width: double.infinity,
                  color: c.bgWarningSubtle,
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
                  child: Row(
                    children: [
                      AppGlyphIcon(AppIcons.alertCircle, size: 18, color: c.textWarning),
                      const SizedBox(width: Space.md),
                      Expanded(child: Text('אין חיבור. מציגים את הצוות השמור.', style: AppText.labelMedium.copyWith(color: c.textWarning))),
                    ],
                  ),
                )
              : null,
          index: filter.index,
          onChanged: (i) => ref.read(teamFilterProvider.notifier).set(TeamFilter.values[i]),
          tabs: [for (final f in TeamFilter.values) AppTabData(f.label)],
          search: TopBarSearch(hint: 'חיפוש בצוות', controller: _search, onChanged: ref.read(teamQueryProvider.notifier).set),
          actions: [if (viewer.isAdmin) AppIconButton(icon: AppIcons.plus, onPressed: () => showInviteSheet(context), semanticLabel: 'הזמנת איש צוות')],
        ),
        if (viewer.isAdmin)
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: const SetupPageContext(path: Paths.team)),
          ),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: UnderTopBar(child: body)),
          ),
        ),
      ],
    );

    return Scaffold(backgroundColor: context.ground, body: pane);
  }

  /// On a computer the list stands at the start edge and the member opens beside it, as customers and projects do. A team
  /// that did not load, or has nobody in it, is one card: there is nothing to open beside it.
  Widget _desk(BuildContext context, Widget body, String? shownId) {
    final list = ref.watch(teamListProvider);
    final team = list.value;
    final viewer = ref.watch(teamViewerProvider);
    final invite = [if (viewer.isAdmin) AppIconButton(icon: AppIcons.plus, onPressed: () => showInviteSheet(context), semanticLabel: 'הזמנת איש צוות')];
    if (list.hasError && team == null || (team?.members.isEmpty ?? false)) {
      return Padding(
        padding: DeskSizes.page(context),
        child: AppCard.pane(
          child: Column(
            children: [
              AppTopBar(tabs: const [AppTabData('צוות')], index: 0, onChanged: (_) {}, actions: team == null ? invite : const []),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }
    return MasterDetail(
      list: Column(
        children: [
          AppTopBar(
            title: 'צוות',
            index: ref.watch(teamFilterProvider).index,
            onChanged: (i) => ref.read(teamFilterProvider.notifier).set(TeamFilter.values[i]),
            tabs: [for (final f in TeamFilter.values) AppTabData(f.label)],
            search: TopBarSearch(hint: 'חיפוש בצוות', controller: _search, onChanged: ref.read(teamQueryProvider.notifier).set, pinned: true),
            actions: invite,
            below: (team?.offline ?? false) ? const AppBanner(message: 'אין חיבור. מציגים את הצוות השמור.', tone: FeedbackTone.warning) : null,
          ),
          if (viewer.isAdmin) const SetupPageContext(path: Paths.team),
          Expanded(child: UnderTopBar(child: body)),
        ],
      ),
      emptyIcon: AppIcons.team,
      emptyText: 'בחרו איש צוות',
      emptyDescription: 'הפרטים שלו ייפתחו כאן.',
      detail: team == null
          ? const MemberPaneSkeleton()
          : shownId == null
          ? null
          : MemberPane(key: ValueKey(shownId), memberId: shownId, onDeleted: () => setState(() => _selected = null)),
    );
  }
}
