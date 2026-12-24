import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/notification_permission.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'notification_permission_state.dart';

/// A line at the top of the notifications page when notifications are off, with the one step that turns them on.
/// Silent once they are on (or cannot be). The tap on its button is the gesture the system needs for the dialog.
class NotificationPermissionBanner extends ConsumerStatefulWidget {
  const NotificationPermissionBanner({super.key});

  /// On a computer, between the banner and the card under it.
  static const double deskGap = 14;

  @override
  ConsumerState<NotificationPermissionBanner> createState() =>
      _NotificationPermissionBannerState();
}

class _NotificationPermissionBannerState
    extends ConsumerState<NotificationPermissionBanner> {
  bool _hidden = false;

  void _enable() {
    ref.read(notificationPermissionProvider.notifier).request().then((result) {
      if (!mounted) return;
      if (result == NotificationPermission.granted)
        AppToast.show(context, 'ההתראות הופעלו', tone: FeedbackTone.success);
    });
  }

  void _hide() {
    ref.read(notificationOfferStoreProvider).hideBanner(DateTime.now());
    setState(() => _hidden = true);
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
    final status = ref.watch(notificationPermissionProvider).value;
    if (_hidden || status == null) return const SizedBox.shrink();
    if (!ref.read(notificationOfferStoreProvider).bannerVisible(DateTime.now()))
      return const SizedBox.shrink();
    final (
      String message,
      String? action,
      VoidCallback? onAction,
    ) = switch (status) {
      NotificationPermission.undecided => (
        'הפעילו התראות כדי לראות הודעות ותורים חדשים ברגע שהם מגיעים.',
        'הפעלת התראות',
        _enable,
      ),
      NotificationPermission.blocked => (
        kIsWeb
            ? 'ההתראות חסומות. אפשר להפעיל אותן בהגדרות האתר של הדפדפן.'
            : 'ההתראות כבויות. אפשר להפעיל אותן בהגדרות המכשיר.',
        kIsWeb ? null : 'פתיחת ההגדרות',
        kIsWeb ? null : _openSettings,
      ),
      NotificationPermission.installFirst => (
        // A window as wide as a computer's is an iPad.
        'כדי לקבל התראות${context.onDesk ? '' : ' באייפון'}, הוסיפו את האפליקציה למסך הבית (שיתוף ← הוספה למסך הבית).',
        null,
        null,
      ),
      NotificationPermission.granted ||
      NotificationPermission.unsupported => ('', null, null),
    };
    if (message.isEmpty) return const SizedBox.shrink();
    if (context.onDesk) {
      return Padding(
        padding: const EdgeInsets.only(bottom: NotificationPermissionBanner.deskGap),
        child: AppBanner(message: message, icon: AppIcons.bell, actionLabel: action, onAction: onAction, primary: true, onClose: _hide),
      );
    }
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
      child: Container(
        padding: const EdgeInsetsDirectional.only(
          start: Space.md,
          end: Space.xs,
          top: Space.sm,
          bottom: Space.xs,
        ),
        decoration: BoxDecoration(
          color: c.bgSurface,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(color: c.borderDefault),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: Space.sm),
              child: AppGlyphIcon(AppIcons.bell, size: 20, color: c.textLink),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: Space.sm),
                    child: Text(
                      message,
                      style: AppText.bodySmall.copyWith(color: c.textPrimary),
                    ),
                  ),
                  if (action != null)
                    Pressable(
                      onTap: onAction,
                      borderRadius: Radii.sm,
                      semanticLabel: action,
                      builder: (_, _) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.sm),
                        child: Text(
                          action,
                          style: AppText.labelMedium.copyWith(
                            color: c.textLink,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: Space.sm),
                ],
              ),
            ),
            AppIconButton(
              icon: AppIcons.close,
              semanticLabel: 'הסתרה',
              onPressed: _hide,
            ),
          ],
        ),
      ),
    );
  }
}
