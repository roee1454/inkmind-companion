import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/notification_permission.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../notifications/permission/notification_permission_state.dart';
import '../widgets/settings_frame.dart';

/// What the badge on the settings list and the card on this page say for each permission state.
({String label, StatusTone tone})? notificationStatusBadge(
  NotificationPermission? p,
) => switch (p) {
  NotificationPermission.granted => (label: 'פעילות', tone: StatusTone.success),
  NotificationPermission.undecided => (
    label: 'כבויות',
    tone: StatusTone.warning,
  ),
  NotificationPermission.blocked => (label: 'חסומות', tone: StatusTone.danger),
  _ => null,
};

/// Whether this device shows notifications. The permission is the device's (or browser's), so it is read from the device
/// and changed here only by asking for it or by sending the user to the device settings; the server keeps no
/// per-category choices, so there are no toggles.
class NotificationsSettingsScreen extends ConsumerStatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  ConsumerState<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends ConsumerState<NotificationsSettingsScreen> {
  bool _busy = false;

  /// Straight from the tap, no `await` before the request (iOS and browsers require the gesture).
  void _enable() {
    final answer = ref.read(notificationPermissionProvider.notifier).request();
    setState(() => _busy = true);
    answer.then((result) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (result == NotificationPermission.granted)
        AppToast.show(context, 'ההתראות הופעלו', tone: FeedbackTone.success);
    });
  }

  Future<void> _openSettings() async {
    final opened = await ref
        .read(notificationPermissionProvider.notifier)
        .openSettings();
    if (!opened && mounted)
      AppToast.show(
        context,
        'פתחו את הגדרות המכשיר והפעילו התראות לאפליקציה',
        tone: FeedbackTone.info,
      );
  }

  @override
  Widget build(BuildContext context) {
    final permission = ref.watch(notificationPermissionProvider);
    return SettingsPageFrame(
      title: 'התראות',
      body: SectionView<NotificationPermission>(
        value: permission,
        onRetry: ref.read(notificationPermissionProvider.notifier).refresh,
        skeleton: const FormSkeleton(fields: 2),
        builder: (context, status) => SettingsForm(
          children: [
            _StatusCard(
              status: status,
              busy: _busy,
              onEnable: _enable,
              onOpenSettings: _openSettings,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xs),
              child: Text(
                'ההרשאה נקבעת לכל מכשיר ודפדפן בנפרד: כדי לקבל התראות גם בטלפון וגם במחשב, מפעילים אותה בכל אחד מהם.',
                style: AppText.bodySmall.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.status,
    required this.busy,
    required this.onEnable,
    required this.onOpenSettings,
  });

  final NotificationPermission status;
  final bool busy;
  final VoidCallback onEnable;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final badge = notificationStatusBadge(status);
    final (String title, String text) = switch (status) {
      NotificationPermission.granted => (
        'ההתראות מופעלות במכשיר הזה',
        'הודעות חדשות מלקוחות, תורים שנקבעו, שונו או בוטלו ועדכונים על הסטודיו.',
      ),
      NotificationPermission.undecided => (
        'ההתראות כבויות',
        'הפעילו כדי לראות הודעות ותורים חדשים ברגע שהם מגיעים.',
      ),
      NotificationPermission.blocked => (
        'ההתראות חסומות',
        kIsWeb
            ? 'הדפדפן חוסם התראות מהאתר הזה. אפשר להפעיל אותן בהגדרות האתר (סמל המנעול ליד הכתובת), ובאייפון בהגדרות ← התראות.'
            : 'ההתראות כבויות לאפליקציה בהגדרות המכשיר. אפשר להפעיל אותן שם.',
      ),
      NotificationPermission.installFirst => (
        'כדי לקבל התראות באייפון צריך להתקין את האפליקציה',
        'ב-Safari לחצו על כפתור השיתוף ובחרו ״הוספה למסך הבית״, ופתחו את האפליקציה משם. נדרש iOS 16.4 ומעלה.',
      ),
      NotificationPermission.unsupported => (
        'המכשיר הזה לא תומך בהתראות',
        'הדפדפן או המכשיר לא מאפשרים להציג התראות מהאפליקציה.',
      ),
    };
    final canOpenSettings = status == NotificationPermission.blocked && !kIsWeb;
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          Row(
            children: [
              Container(
                width: Sizes.controlSm,
                height: Sizes.controlSm,
                decoration: BoxDecoration(
                  color: c.bgSubtle,
                  shape: BoxShape.circle,
                ),
                child: Icon(AppIcons.bell, size: 20, color: c.iconSecondary),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Text(
                  title,
                  style: AppText.labelLarge.copyWith(color: c.textPrimary),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: Space.sm),
                StatusBadge(label: badge.label, tone: badge.tone, dot: false),
              ],
            ],
          ),
          Text(text, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          if (status == NotificationPermission.undecided)
            AppButton(
              label: 'הפעלת התראות',
              icon: AppIcons.bell,
              expand: true,
              loading: busy,
              onPressed: onEnable,
            ),
          if (canOpenSettings)
            AppButton(
              label: 'פתיחת הגדרות המכשיר',
              style: AppButtonStyle.secondary,
              icon: AppIcons.settings,
              expand: true,
              onPressed: onOpenSettings,
            ),
        ],
      ),
    );
  }
}
