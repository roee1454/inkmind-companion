import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/notification_permission.dart';
import '../../notifications/permission/notification_permission_state.dart';
import '../widgets/biometric_permission_card.dart';
import '../widgets/keep_awake_card.dart';
import '../widgets/microphone_permission_card.dart';
import '../widgets/notification_permission_card.dart';
import '../widgets/settings_frame.dart';

/// Everything this device lets the app do, in one page: notifications, microphone and biometric sign-in. A new permission is one more
/// `PermissionCard` in the list below.
class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationPermissionProvider);
    return SettingsPageFrame(
      title: 'הרשאות',
      body: SettingsForm(
        children: [
          SectionView<NotificationPermission>(
            value: notifications,
            onRetry: ref.read(notificationPermissionProvider.notifier).refresh,
            skeleton: const FormSkeleton(fields: 2),
            builder: (context, status) =>
                NotificationPermissionCard(status: status),
          ),
          const MicrophonePermissionCard(),
          const KeepAwakeCard(),
          const BiometricPermissionCard(),
        ],
      ),
    );
  }
}
