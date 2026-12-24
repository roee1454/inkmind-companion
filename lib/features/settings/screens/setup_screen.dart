import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../ui/ui.dart';
import '../../onboarding/data/setup_repository.dart';
import '../../onboarding/state/setup_state.dart';
import '../../onboarding/widgets/setup_stages.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';

/// The studio setup on a computer: a page beside the settings list, with the three stages and the steps of each. It gives
/// way to the first settings page once nothing is left, once the studio hid it, and for whoever does not set the studio up.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(visibleSetupProvider);
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    final AsyncValue<StudioSetup> loaded = admin ? ref.watch(setupProvider) : const AsyncLoading();
    if (setup == null && (!admin || loaded.hasValue)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(SettingsPaths.whatsapp);
      });
    }
    return SettingsPageFrame(
      title: 'הכנת הסטודיו',
      fill: true,
      actions: [
        if (setup != null && setup.botReady)
          AppButton(label: 'הסתרה', style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: () => _hide(context, ref)),
      ],
      body: SectionView<StudioSetup>(
        value: setup == null && !loaded.hasError ? const AsyncLoading() : loaded,
        onRetry: () => ref.invalidate(setupProvider),
        skeleton: const SetupStagesSkeleton(),
        builder: (context, data) => SettingsForm(children: [SetupStages(setup: data)]),
      ),
    );
  }

  static Future<void> _hide(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(setupProvider.notifier).hide();
    } on AppError catch (e) {
      if (context.mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
    }
  }
}
