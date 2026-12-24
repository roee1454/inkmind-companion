import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/notification_permission.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../notifications/permission/notification_permission_state.dart';
import '../../team/data/team_models.dart';
import '../../team/logic/team_format.dart';
import '../../team/state/team_state.dart';
import '../../team/widgets/member_row.dart';
import '../logic/notification_choice_words.dart';
import '../settings_paths.dart';
import '../sheets/notification_choice_sheet.dart';
import '../state/settings_state.dart';
import '../widgets/notification_choice_panel.dart';
import '../widgets/settings_frame.dart';

/// What the signed-in member is told about, on every device of theirs: on or off, and which notifications. Owners and
/// admins also see the choice of each member of the team and can set it. Whether this device may show notifications at all
/// stays on the permissions page, which opens this one.
class NotificationChoicesScreen extends ConsumerWidget {
  const NotificationChoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewer = ref.watch(settingsViewerProvider);
    final device = ref.watch(notificationPermissionProvider).value;
    final card = context.onCard;
    return SettingsPageFrame(
      title: 'ניהול התראות',
      fill: true,
      backTo: SettingsPaths.permissions,
      body: SectionView<TeamSnapshot>(
        value: ref.watch(teamListProvider),
        onRetry: ref.read(teamListProvider.notifier).retry,
        skeleton: card ? const _DeskSkeleton() : null,
        builder: (context, team) {
          final me = team.members.where((m) => m.id == viewer.id).firstOrNull;
          if (me == null) {
            return AppEmptyState(
              icon: AppIcons.alertCircle,
              title: 'לא מצאנו את החשבון שלך בצוות',
              description: 'נסו לטעון שוב.',
              actionLabel: 'ניסיון חוזר',
              onAction: ref.read(teamListProvider.notifier).retry,
            );
          }
          final others = viewer.isAdmin
              ? [
                  for (final m in team.members)
                    if (m.id != me.id && m.active) m,
                ]
              : const <TeamMember>[];
          return SettingsForm(
            children: [
              if (device != null && device != NotificationPermission.granted) _DeviceNotice(status: device),
              NotificationChoicePanel(member: me, self: true),
              if (others.isNotEmpty && card)
                _TeamChoices(members: others)
              else if (others.isNotEmpty)
                SettingsGroup(
                  title: 'מה מגיע לצוות',
                  margin: EdgeInsets.zero,
                  footer: notificationUnassignedRule,
                  children: [for (final m in others) _MemberChoiceRow(member: m)],
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The choice is kept for every device, and this one does not show notifications yet: say so, with the way out.
class _DeviceNotice extends ConsumerWidget {
  const _DeviceNotice({required this.status});

  final NotificationPermission status;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (status) {
    NotificationPermission.undecided => AppBanner(
      message: 'במכשיר הזה ההתראות עוד לא מופעלות.',
      tone: FeedbackTone.warning,
      actionLabel: 'הפעלה',
      // Straight from the tap: iOS and browsers ask only inside the gesture.
      onAction: () => ref.read(notificationPermissionProvider.notifier).request(),
    ),
    NotificationPermission.unsupported => AppBanner(
      title: context.onCard ? 'המכשיר הזה לא מציג התראות מהאפליקציה' : null,
      message: context.onCard
          ? 'הבחירה חלה על שאר המכשירים שלך.'
          : 'המכשיר הזה לא מציג התראות מהאפליקציה. הבחירה חלה על שאר המכשירים שלך.',
      tone: FeedbackTone.neutral,
    ),
    _ => AppBanner(
      title: context.onCard ? 'במכשיר הזה ההתראות לא מופעלות' : null,
      message: context.onCard ? 'במסך ההרשאות כתוב מה לעשות.' : 'במכשיר הזה ההתראות לא מופעלות. במסך ההרשאות כתוב מה לעשות.',
      tone: FeedbackTone.warning,
      actionLabel: 'להרשאות',
      onAction: () => goBack(context, fallback: SettingsPaths.permissions),
    ),
  };
}

/// What reaches each of the team, on a computer: a press on a name opens the choice in place, one at a time.
class _TeamChoices extends StatefulWidget {
  const _TeamChoices({required this.members});

  final List<TeamMember> members;

  @override
  State<_TeamChoices> createState() => _TeamChoicesState();
}

class _TeamChoicesState extends State<_TeamChoices> {
  String? _open;

  @override
  Widget build(BuildContext context) => SettingsGroup(
    title: 'מה מגיע לצוות',
    intro: notificationUnassignedRule,
    margin: EdgeInsets.zero,
    children: [
      for (final m in widget.members)
        SettingsLine(
          key: ValueKey(m.id),
          leading: MemberAvatar(member: m),
          title: m.name,
          note: roleLabel(m.role),
          state: m.notificationsEnabled
              ? SettingsLineValue(levelShort(m.notificationLevel, mine: false))
              : const StatusBadge(label: 'כבויות', tone: StatusTone.warning, dot: false),
          expanded: _open == m.id,
          onTap: () => setState(() => _open = _open == m.id ? null : m.id),
          below: _open == m.id ? _choice(context, m) : null,
        ),
    ],
  );

  Widget _choice(BuildContext context, TeamMember m) {
    final c = context.colors;
    // Under the name, not under the picture; a narrow card has no room for that.
    final inset = MediaQuery.sizeOf(context).width < Breakpoints.wide ? 0.0 : 52.0;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: inset, bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 1, color: c.borderHair),
          NotificationChoicePanel(member: m, self: false),
          Container(height: 1, color: c.borderHair),
          const SizedBox(height: Space.md),
          Text(
            'הבחירה שמורה בחשבון של ${firstNameOf(m.name)}, ואפשר לשנות אותה גם משם.',
            style: AppText.bodySmall.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// The page on a computer while it loads.
class _DeskSkeleton extends StatelessWidget {
  const _DeskSkeleton();

  @override
  Widget build(BuildContext context) => const SettingsForm(
    children: [
      SettingsLineSkeleton(title: 'לקבל התראות', note: 130, end: AppSkeleton(width: 46, height: 28, radius: Radii.full)),
      SettingsGroup(
        title: 'מה מגיע אליי',
        intro: notificationChoiceRule,
        margin: EdgeInsets.zero,
        children: [
          SettingsLineSkeleton(mark: AppSkeleton.circle(size: 22), titleWidth: 150, note: 300, end: null),
          SettingsLineSkeleton(mark: AppSkeleton.circle(size: 22), titleWidth: 170, note: 270, end: null),
          SettingsLineSkeleton(mark: AppSkeleton.circle(size: 22), titleWidth: 210, note: 240, end: null),
        ],
      ),
    ],
  );
}

/// A member of the team with their choice in a few words; the row opens the sheet that changes it.
class _MemberChoiceRow extends StatelessWidget {
  const _MemberChoiceRow({required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // The name keeps most of the row: the choice takes what it needs up to a share of the width, then shortens.
    return LayoutBuilder(
      builder: (context, box) => AppListRow(
        title: member.name,
        subtitle: roleLabel(member.role),
        leading: MemberAvatar(member: member),
        showDivider: false,
        onTap: () => showNotificationChoiceSheet(context, member),
        trailing: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth * 0.45),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.sm,
            children: [
              Flexible(
                child: member.notificationsEnabled
                    ? Text(
                        levelShort(member.notificationLevel, mine: false),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySmall.copyWith(color: c.textSecondary),
                      )
                    : const StatusBadge(label: 'כבויות', tone: StatusTone.warning, dot: false),
              ),
              AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
