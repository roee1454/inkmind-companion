import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/team_format.dart';
import '../sheets/invite_sheets.dart';
import '../sheets/member_sheet.dart';
import '../state/team_state.dart';
import '../widgets/member_row.dart';

/// The studio's team: search, a filter and the list, with loading, empty, error and offline states.
/// Tapping a member opens their details; admins can invite from the header.
class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  final _search = TextEditingController();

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
      body = RefreshIndicator(
        onRefresh: ref.read(teamListProvider.notifier).refresh,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: visible.length,
          itemBuilder: (_, i) => MemberRow(
            member: visible[i],
            isMe: visible[i].id == viewer.id,
            showDivider: i < visible.length - 1,
            onTap: () => showMemberSheet(context, visible[i].id),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                if (snapshot?.offline ?? false)
                  Container(
                    width: double.infinity,
                    color: c.bgWarningSubtle,
                    padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
                    child: Row(
                      children: [
                        Icon(AppIcons.alertCircle, size: 18, color: c.textWarning),
                        const SizedBox(width: Space.md),
                        Expanded(child: Text('אין חיבור. מציגים את הצוות השמור.', style: AppText.labelMedium.copyWith(color: c.textWarning))),
                      ],
                    ),
                  ),
                SizedBox(
                  height: 72,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                    child: Row(
                      children: [
                        Text('צוות', style: AppText.titleLarge.copyWith(color: c.textPrimary)),
                        const Spacer(),
                        if (total > 0)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: Space.sm),
                            child: Text(total == 1 ? 'חבר אחד' : '$total חברים', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                          ),
                        if (viewer.isAdmin) AppIconButton(icon: AppIcons.plus, onPressed: () => showInviteSheet(context), semanticLabel: 'הזמנת איש צוות'),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                  child: AppSearchField(hint: 'חיפוש בצוות', controller: _search, onChanged: ref.read(teamQueryProvider.notifier).set),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md),
                  child: AppSegmentedControl(
                    options: [for (final f in TeamFilter.values) f.label],
                    selectedIndex: TeamFilter.values.indexOf(filter),
                    onChanged: (i) => ref.read(teamFilterProvider.notifier).set(TeamFilter.values[i]),
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
