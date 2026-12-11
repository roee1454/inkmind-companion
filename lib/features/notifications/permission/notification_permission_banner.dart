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
        'כדי לקבל התראות באייפון, הוסיפו את האפליקציה למסך הבית (שיתוף ← הוספה למסך הבית).',
        null,
        null,
      ),
      NotificationPermission.granted ||
      NotificationPermission.unsupported => ('', null, null),
    };
    if (message.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
      child: Container(
        padding: const EdgeInsetsDirectional.only(
          start: Space.md,
          end: Space.xs,
          top: Space.md,
          bottom: Space.sm,
        ),
        decoration: BoxDecoration(
          color: c.bgSurface,
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(color: c.borderDefault),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: c.bgAccentSubtle,
                borderRadius: Radii.circular(Radii.sm),
              ),
              child: Icon(AppIcons.bell, size: 18, color: c.textLink),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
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
                    const SizedBox(height: Space.xs),
                ],
              ),
            ),
            AppIconButton(
              icon: AppIcons.close,
              semanticLabel: 'הסתרה',
              onPressed: () {
                ref
                    .read(notificationOfferStoreProvider)
                    .hideBanner(DateTime.now());
                setState(() => _hidden = true);
              },
            ),
          ],
        ),
      ),
    );
  }
}
