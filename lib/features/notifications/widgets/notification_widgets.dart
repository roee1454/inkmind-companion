import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/notification_models.dart';
import '../logic/notification_format.dart';

/// The round icon of a system notification, coloured by its tone.
class NotificationIcon extends StatelessWidget {
  const NotificationIcon(this.type, {super.key});
  final NotificationType type;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (IconData icon, Color bg, Color fg) = switch (type) {
      NotificationType.info => (AppIcons.info, c.bgAccentSubtle, c.textLink),
      NotificationType.success => (
        AppIcons.check,
        c.bgSuccessSubtle,
        c.textSuccess,
      ),
      NotificationType.warning => (
        AppIcons.alertCircle,
        c.bgWarningSubtle,
        c.textWarning,
      ),
      NotificationType.error => (
        AppIcons.alertCircle,
        c.bgDangerSubtle,
        c.textDanger,
      ),
    };
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: 20, color: fg),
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

/// One row: who or what (avatar for a customer's message, tone icon for the system), title, text, time and an unread dot.
/// Tapping opens what the notification is about; the menu button offers mark-as-read and delete.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.notification,
    required this.now,
    required this.onTap,
    required this.onMenu,
  });

  final AppNotification notification;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = notification;
    final unread = !n.read;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.none,
      semanticLabel: '${unread ? 'לא נקראה. ' : ''}${n.title}. ${n.message}',
      builder: (_, pressed) => Container(
        padding: const EdgeInsetsDirectional.only(
          start: Space.lg,
          end: Space.xs,
          top: Space.md,
          bottom: Space.md,
        ),
        decoration: BoxDecoration(
          color: pressed
              ? c.bgSubtle
              : (unread
                    ? c.bgAccentSubtle.withValues(alpha: 0.45)
                    : c.bgSurface),
          border: Border(top: BorderSide(color: c.borderDefault)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            n.isWhatsApp
                ? AppAvatar(initials: _initials(n.title))
                : NotificationIcon(n.type),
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
                          style: AppText.labelLarge.copyWith(
                            color: c.textPrimary,
                            fontWeight: unread ? FontWeight.w700 : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      Text(
                        notificationTime(n.createdAt, now),
                        style: AppText.caption.copyWith(
                          color: unread ? c.textBrand : c.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    n.message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodySmall.copyWith(
                      color: unread ? c.textPrimary : c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: Sizes.controlSm,
              child: Column(
                children: [
                  AppIconButton(
                    icon: AppIcons.more,
                    onPressed: onMenu,
                    semanticLabel: 'פעולות להתראה',
                  ),
                  if (unread)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: c.actionPrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ],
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
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.md,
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
