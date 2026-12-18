import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/notification_models.dart';
import '../logic/notification_format.dart';

/// The glyph of a system notification: what it is about (taken from where it leads), or its tone when it leads nowhere.
IconData notificationGlyph(NotificationType type, String? link) {
  final path = (link ?? '').split('?').first;
  bool under(String root) => path == root || path.startsWith('$root/');
  if (under('/calendar')) return AppIcons.calendar;
  if (under('/payments')) return AppIcons.wallet;
  if (under('/bot-cards') || under('/chats/decisions')) return AppIcons.decisions;
  if (under('/conversations') || under('/chats')) return AppIcons.chat;
  if (under('/customers')) return AppIcons.users;
  if (under('/projects')) return AppIcons.folder;
  if (under('/team')) return AppIcons.team;
  if (under('/waitlist')) return AppIcons.clock;
  if (under('/closures')) return AppIcons.closures;
  if (path == '/settings/customer-bot' || path == '/settings/ai')
    return AppIcons.bot;
  if (under('/settings')) return AppIcons.settings;
  return switch (type) {
    NotificationType.success => AppIcons.check,
    NotificationType.warning || NotificationType.error => AppIcons.alertCircle,
    NotificationType.info => AppIcons.info,
  };
}

/// The tile of a system notification. A customer is a circle with initials; the system is a rounded square, so the
/// two kinds read apart at a glance. Its colour is the tone, its glyph is what the notification is about.
class NotificationIcon extends StatelessWidget {
  const NotificationIcon(this.type, {super.key, this.link});
  final NotificationType type;
  final String? link;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg) = switch (type) {
      NotificationType.info => (c.bgAccentSubtle, c.textLink),
      NotificationType.success => (c.bgSuccessSubtle, c.textSuccess),
      NotificationType.warning => (c.bgWarningSubtle, c.textWarning),
      NotificationType.error => (c.bgDangerSubtle, c.textDanger),
    };
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: Radii.circular(Radii.md),
      ),
      child: Icon(notificationGlyph(type, link), size: 20, color: fg),
    );
  }
}

/// The tone's name for screen readers.
String notificationTypeLabel(NotificationType t) => switch (t) {
  NotificationType.info => 'מידע',
  NotificationType.success => 'הצלחה',
  NotificationType.warning => 'אזהרה',
  NotificationType.error => 'שגיאה',
};

/// One row: who or what (avatar for a customer's message, a tile for the system), title, text and time. An unread row has
/// a dot on its picture, a bold title and a blue time; a read one steps back. Tapping opens what the notification is
/// about; the menu button offers mark-as-read and delete.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.notification,
    required this.now,
    required this.onTap,
    required this.onMenu,
    this.showDivider = true,
  });

  final AppNotification notification;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  /// The hairline under the row, which starts under the text, not under the picture. Off for the last row of a day.
  final bool showDivider;

  static const double _picture = 40;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = notification;
    final unread = !n.read;
    return GestureDetector(
      onLongPress: onMenu,
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.none,
        semanticLabel: '${unread ? 'לא נקראה. ' : ''}${n.title}. ${n.message}',
        builder: (_, pressed) => Container(
          color: pressed ? c.bgSubtle : c.bgSurface,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: Space.lg,
                  end: Space.xs,
                  // 10 + the 44 pt menu target + 10 is the 64 pt of a one line row.
                  top: 10,
                  bottom: 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        n.isWhatsApp
                            ? AppAvatar(
                                initials: _initials(n.title),
                                colorKey: n.title,
                                size: AvatarSize.medium,
                              )
                            : NotificationIcon(n.type, link: n.link),
                        if (unread)
                          PositionedDirectional(
                            end: -2,
                            top: -2,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: c.textLink,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: c.bgSurface,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  n.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.labelMedium.copyWith(
                                    color: unread
                                        ? c.textPrimary
                                        : c.textSecondary,
                                    fontWeight: unread
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: Space.sm),
                              Text(
                                notificationTime(n.createdAt, now),
                                style: AppText.caption.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            n.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodySmall.copyWith(
                              color: unread ? c.textPrimary : c.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Pressable(
                      onTap: onMenu,
                      borderRadius: Radii.full,
                      semanticLabel: 'פעולות להתראה',
                      builder: (_, _) => SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          AppIcons.more,
                          size: 18,
                          color: c.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (showDivider)
                PositionedDirectional(
                  start: Space.lg + _picture + Space.md,
                  end: 0,
                  bottom: 0,
                  height: 1,
                  child: ColoredBox(color: c.borderDefault),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// A customer's name gives two letters; a bare phone number or a one-word sender gives its first character.
  static String? _initials(String title) {
    final parts = title
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty || RegExp(r'^[+\d]').hasMatch(parts.first)) return null;
    String first(String w) => String.fromCharCode(w.runes.first);
    return parts.length == 1
        ? first(parts.first)
        : first(parts.first) + first(parts.last);
  }
}

/// "היום" / "אתמול" / ... above a day's rows.
class DayHeader extends StatelessWidget {
  const DayHeader(this.group, {super.key});
  final DayGroup group;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      color: c.bgCanvas,
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.lg,
        Space.lg,
        Space.lg,
        Space.sm,
      ),
      child: Text(
        group.label,
        style: AppText.labelMedium.copyWith(color: c.textSecondary),
      ),
    );
  }
}

/// A banner shown above the list while the server cannot be reached and the saved list is on screen.
class OfflineBar extends StatelessWidget {
  const OfflineBar({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      color: c.bgWarningSubtle,
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 10),
      child: Row(
        children: [
          Icon(AppIcons.alertCircle, size: 18, color: c.textWarning),
          const SizedBox(width: Space.md),
          Expanded(
            child: Text(
              'אין חיבור. מציגים התראות שמורות.',
              style: AppText.labelMedium.copyWith(color: c.textWarning),
            ),
          ),
          Pressable(
            onTap: onRetry,
            borderRadius: Radii.sm,
            builder: (_, _) => Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: Text(
                'ניסיון חוזר',
                style: AppText.labelMedium.copyWith(color: c.textLink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
