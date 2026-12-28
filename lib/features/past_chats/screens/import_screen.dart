import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/back_navigation.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../onboarding/data/setup_repository.dart' show SetupStepId;
import '../../onboarding/state/setup_state.dart';
import '../../settings/settings_paths.dart';
import '../../settings/state/settings_state.dart' show settingsViewerProvider;
import '../../settings/widgets/settings_frame.dart';
import '../logic/file_pick.dart';
import '../state/import_state.dart';
import '../widgets/import_chats.dart';
import '../widgets/import_range.dart';
import '../widgets/import_sending.dart';
import '../widgets/import_start.dart';

/// "היסטוריית שיחות": brings the studio's WhatsApp chats in from the file the desktop program saved. One question on each
/// step (how far back, which chats) and one button that says what it does; back is the step before.
///
/// The step is kept while the app is open, so whoever leaves in the middle finds it where it was.
class ImportScreen extends ConsumerWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(importProvider.select((s) => s.step));
    final import = ref.read(importProvider.notifier);
    // The browser's menu of files opens at the button that was pressed.
    void pick(Rect? at) => import.open(() => ref.read(pastFilePickerProvider)(at));
    return SettingsPageFrame(
      title: 'היסטוריית שיחות',
      fill: true,
      showStage: step == ImportStep.file || step == ImportStep.done,
      onBack: step == ImportStep.range || step == ImportStep.chats ? import.back : null,
      body: !ref.watch(settingsViewerProvider).isAdmin
          ? const Align(
              alignment: Alignment.topCenter,
              child: SettingsColumn(child: Padding(padding: EdgeInsets.all(Space.lg), child: ReadOnlyNotice())),
            )
          : switch (step) {
              ImportStep.file => ImportStart(onPick: pick, onNone: () => _none(context, ref)),
              ImportStep.range => ImportRangeStep(onOtherFile: pick),
              ImportStep.chats => const ImportChatsStep(),
              ImportStep.sending => const ImportSending(),
              ImportStep.done => const ImportDone(),
            },
    );
  }

  /// "I have no chats to bring": the step of the setup is over with.
  Future<void> _none(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(setupProvider.notifier).skip(SetupStepId.pastChats);
      if (context.mounted) goBack(context, fallback: SettingsPaths.home);
    } on Exception {
      if (context.mounted) AppToast.show(context, 'לא הצלחנו לשמור. נסו שוב.', tone: FeedbackTone.danger);
    }
  }
}
