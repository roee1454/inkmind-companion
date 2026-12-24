import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/notification_models.dart';
import '../logic/notification_format.dart';

/// The glyph of a system notification: what it is about (taken from where it leads), or its tone when it leads nowhere.
AppGlyph notificationGlyph(NotificationType type, String? link) {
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
      NotificationType.info => (c.bgAccentSubtle, context.onDesk ? c.textBrand : c.textLink),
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
      child: AppGlyphIcon(notificationGlyph(type, link), size: 20, color: fg),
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
    final phone = context.onPhone;
    return GestureDetector(
      onLongPress: onMenu,
      child: Padding(
        padding: phone ? const EdgeInsets.symmetric(horizontal: Space.lg) : const EdgeInsets.symmetric(horizontal: Space.md, vertical: 3),
        child: Pressable(
          onTap: onTap,
          borderRadius: phone ? Radii.none : Radii.lg,
          wash: true,
          semanticLabel: '${unread ? 'לא נקראה. ' : ''}${n.title}. ${n.message}',
          builder: (_, pressed) => AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: phone
                ? const EdgeInsets.symmetric(vertical: Space.md)
                : const EdgeInsetsDirectional.only(
                    start: Space.md,
                    end: Space.xs,
                    top: Space.sm,
                    bottom: Space.sm,
                  ),
            // On a phone the row stands on the page; what was not read yet has a dot and a bold name.
            decoration: phone
                ? BoxDecoration(border: Border(bottom: BorderSide(color: c.borderDefault)))
                : BoxDecoration(
              // Unread cards are a soft tint of the accent, read ones are plain and quiet.
              color: pressed
                  ? c.bgSubtle
                  : unread
                  ? c.bgAccentSubtle.withValues(alpha: 0.45)
                  : c.bgSurface,
              borderRadius: Radii.circular(Radii.lg),
              border: Border.all(
                color: unread ? Colors.transparent : c.borderDefault.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                n.isWhatsApp
                    ? AppAvatar(
                        initials: initialsFor(n.title),
                        colorKey: n.title,
                        size: AvatarSize.medium,
                      )
                    : NotificationIcon(n.type, link: n.link),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (phone && unread) ...[
                            Container(width: 9, height: 9, decoration: BoxDecoration(color: c.actionPrimary, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              n.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (phone ? AppText.labelLarge : AppText.labelMedium).copyWith(
                                color: unread ? c.textPrimary : c.textSecondary,
                                fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: Space.sm),
                          Text(
                            notificationTime(n.createdAt, now),
                            style: context.meta.copyWith(color: c.textTertiary),
                          ),
                        ],
                      ),
                      Text(
                        n.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.under.copyWith(
                          color: c.textSecondary,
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
                    width: 36,
                    height: 36,
                    child: AppGlyphIcon(AppIcons.more, size: 16, color: c.textTertiary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A customer's name gives two letters; a bare phone number or a one-word sender gives its first character.
  static String? initialsFor(String title) {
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
    if (context.onPhone) {
      return Padding(padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0), child: SectionHeader(title: group.label));
    }
    return Container(
      width: double.infinity,
      color: c.bgCanvas,
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.xl,
        Space.lg,
        Space.lg,
        Space.xs,
      ),
      child: Text(
        group.label,
        style: context.meta.copyWith(color: c.textTertiary, fontWeight: FontWeight.w600),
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
          AppGlyphIcon(AppIcons.alertCircle, size: 18, color: c.textWarning),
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
