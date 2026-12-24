import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../ui/ui.dart';
import '../state/dev_tools_state.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/settings_list_group.dart';

/// Reset buttons for test data. Shown to admins only, and only when the server says it is a development deployment, so a
/// production build never offers them. Every button asks first and names what goes with it.
class DevToolsGroup extends ConsumerWidget {
  const DevToolsGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(settingsViewerProvider).isAdmin)
      return const SizedBox.shrink();
    if (ref.watch(devToolsEnabledProvider).value != true)
      return const SizedBox.shrink();
    const title = 'כלי פיתוח';
    const footer = 'מוחק נתונים באמת, ולא ניתן לשחזר. זמין רק בסביבת הפיתוח.';
    final card = context.onCard;
    final rows = [
      for (final scope in DevResetScope.values)
        SettingsNavRow(
          icon: AppIcons.trash,
          title: 'איפוס ${scope.label}',
          subtitle: scope.consequence,
          subtitleMaxLines: card ? 3 : 1,
          onTap: () => _confirmAndReset(context, ref, scope),
        ),
    ];
    return card ? SettingsListGroup(title: title, footer: footer, rows: rows) : SettingsGroup(title: title, footer: footer, children: rows);
  }

  Future<void> _confirmAndReset(
    BuildContext context,
    WidgetRef ref,
    DevResetScope scope,
  ) async {
    final sure = await showAppDialog(
      context,
      title: 'איפוס ${scope.label}',
      body: '${scope.consequence}\nאי אפשר לשחזר.',
      confirmLabel: 'מחיקה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !context.mounted) return;
    try {
      await ref.read(devToolsRepositoryProvider).reset(scope);
      if (context.mounted) AppToast.show(context, '${scope.label} אופסו');
    } on AppError catch (e) {
      if (context.mounted)
        AppToast.show(context, e.message, tone: FeedbackTone.danger);
    }
  }
}
