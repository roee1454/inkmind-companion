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
