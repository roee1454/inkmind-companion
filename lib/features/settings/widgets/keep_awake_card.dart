import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/keep_awake.dart';
import '../../../core/platform/device_apis.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'permission_card.dart';

/// Keeps the screen on while the app is open, for a phone or tablet that stands in the studio. Shown only where the browser
/// can do it. The choice belongs to this device.
class KeepAwakeCard extends ConsumerWidget {
  const KeepAwakeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(deviceApisProvider).canKeepAwake) return const SizedBox.shrink();
    final on = ref.watch(keepAwakeProvider);
    final c = context.colors;
    return PermissionCard(
      icon: AppIcons.sun,
      title: 'מסך ער',
      text: 'המסך לא ייכבה כל עוד האפליקציה פתוחה על המסך, למשל כשהטלפון או הטאבלט עומדים בסטודיו. זה צורך יותר סוללה. ההגדרה נשמרת למכשיר הזה בלבד.',
      badge: on ? (label: 'פעיל', tone: StatusTone.success) : (label: 'כבוי', tone: StatusTone.neutral),
      children: [
        Row(
          children: [
            Expanded(child: Text('להשאיר את המסך דלוק', style: AppText.labelMedium.copyWith(color: c.textPrimary))),
            AppSwitch(value: on, semanticLabel: 'מסך ער', onChanged: ref.read(keepAwakeProvider.notifier).set),
          ],
        ),
      ],
    );
  }
}
