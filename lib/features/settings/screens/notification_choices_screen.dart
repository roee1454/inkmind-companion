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
    return SettingsPageFrame(
      title: 'ניהול התראות',
      backTo: SettingsPaths.permissions,
      body: SectionView<TeamSnapshot>(
        value: ref.watch(teamListProvider),
        onRetry: ref.read(teamListProvider.notifier).retry,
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
              if (others.isNotEmpty)
                SettingsGroup(
                  title: 'מה מגיע לצוות',
                  margin: EdgeInsets.zero,
                  footer: 'פנייה שעוד לא שויכה למקעקע מגיעה לבעלים ולמנהלים, ולמי שבחר לקבל את כל התראות המערכת.',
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
    NotificationPermission.unsupported => const AppBanner(
      message: 'המכשיר הזה לא מציג התראות מהאפליקציה. הבחירה חלה על שאר המכשירים שלך.',
      tone: FeedbackTone.neutral,
    ),
    _ => AppBanner(
      message: 'במכשיר הזה ההתראות לא מופעלות. במסך ההרשאות כתוב מה לעשות.',
      tone: FeedbackTone.warning,
      actionLabel: 'להרשאות',
      onAction: () => goBack(context, fallback: SettingsPaths.permissions),
    ),
  };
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
