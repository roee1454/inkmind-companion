import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/device_apis.dart';
import '../../../core/platform/microphone_permission.dart';
import '../../../core/platform/notification_permission.dart';
import '../../notifications/permission/notification_permission_state.dart';
import '../widgets/biometric_permission_card.dart';
import '../widgets/keep_awake_card.dart';
import '../widgets/microphone_permission_card.dart';
import '../widgets/notification_permission_card.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../widgets/settings_frame.dart';

/// Everything this device lets the app do, in one page: what it may show and record, and how you sign in. Rows of the same
/// kind as the settings list, so a new permission is one more `PermissionRow` in a group below.
class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (context.onCard) return const _DeskPage();
    final notifications = ref.watch(notificationPermissionProvider);
    return SettingsPageFrame(
      title: 'הרשאות',
      body: SettingsForm(
        children: [
          SettingsGroup(
            title: 'במכשיר הזה',
            margin: EdgeInsets.zero,
            footer: 'ההרשאות האלה נקבעות לכל מכשיר ודפדפן בנפרד. מה שבוחרים בניהול התראות חל על כל המכשירים.',
            children: [
              SectionView<NotificationPermission>(
                value: notifications,
                onRetry: ref.read(notificationPermissionProvider.notifier).refresh,
                skeleton: const Padding(
                  padding: EdgeInsets.all(Space.lg),
                  child: AppSkeleton(height: Sizes.controlMd, radius: Radii.md),
                ),
                builder: (context, status) => NotificationPermissionCard(status: status),
              ),
              if (ref.watch(microphonePermissionProvider).hasValue) const MicrophonePermissionCard(),
              if (ref.watch(deviceApisProvider).canKeepAwake) const KeepAwakeCard(),
            ],
          ),
          const SettingsGroup(
            title: 'כניסה לחשבון',
            margin: EdgeInsets.zero,
            children: [BiometricPermissionCard()],
          ),
        ],
      ),
    );
  }
}

/// The page on a computer: every permission is one line, what it is and what it means now, how it stands, what can be done.
/// The two lines about notifications stand together at the top.
class _DeskPage extends ConsumerWidget {
  const _DeskPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationPermissionProvider);
    final hasMicrophone = ref.watch(microphonePermissionProvider).hasValue;
    final canKeepAwake = ref.watch(deviceApisProvider).canKeepAwake;
    return SettingsPageFrame(
      title: 'הרשאות',
      fill: true,
      body: SettingsForm(
        children: [
          SettingsGroup(
            title: 'התראות',
            margin: EdgeInsets.zero,
            children: [
              if (notifications.value case final status?)
                NotificationPermissionCard(status: status)
              else if (notifications.hasError)
                SettingsLine(
                  title: 'במכשיר הזה',
                  note: 'לא הצלחנו לבדוק אם ההתראות מופעלות.',
                  wraps: true,
                  control: AppButton(
                    label: 'ניסיון חוזר',
                    style: AppButtonStyle.secondary,
                    size: AppButtonSize.small,
                    onPressed: ref.read(notificationPermissionProvider.notifier).refresh,
                  ),
                )
              else
                const SettingsLineSkeleton(title: 'במכשיר הזה', note: 240, end: AppSkeleton(width: 52, height: 14)),
              const NotificationChoicesLink(),
            ],
          ),
          if (hasMicrophone || canKeepAwake)
            SettingsGroup(
              title: 'עוד במכשיר הזה',
              margin: EdgeInsets.zero,
              children: [if (hasMicrophone) const MicrophonePermissionCard(), if (canKeepAwake) const KeepAwakeCard()],
            ),
          const SettingsGroup(title: 'כניסה לחשבון', margin: EdgeInsets.zero, children: [BiometricPermissionCard()]),
        ],
      ),
    );
  }
}
