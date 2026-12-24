import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/keep_awake.dart';
import '../../../ui/ui.dart';
import 'permission_row.dart';
import 'settings_frame.dart' show SwitchRow;

/// Keeps the screen on while the app is open, for a phone or tablet that stands in the studio. Shown only where the browser
/// can do it. The choice belongs to this device.
class KeepAwakeCard extends ConsumerWidget {
  const KeepAwakeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(keepAwakeProvider);
    if (context.onCard) {
      return SwitchRow(
        title: 'השארת המסך דלוק',
        description: 'המסך לא ייכבה כל עוד האפליקציה פתוחה, למשל טאבלט שעומד בסטודיו. מוריד סוללה מהר יותר.',
        value: on,
        onChanged: ref.read(keepAwakeProvider.notifier).set,
      );
    }
    return PermissionRow(
      icon: AppIcons.sun,
      title: 'השארת המסך דלוק',
      text: 'המסך לא ייכבה כל עוד האפליקציה פתוחה, למשל כשהטלפון או הטאבלט עומדים בסטודיו. מוריד סוללה מהר יותר.',
      trailing: AppSwitch(value: on, semanticLabel: 'השארת המסך דלוק', onChanged: ref.read(keepAwakeProvider.notifier).set),
    );
  }
}
