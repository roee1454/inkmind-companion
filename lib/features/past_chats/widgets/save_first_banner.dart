import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../../onboarding/data/setup_repository.dart' show SetupStepId;
import '../../onboarding/state/setup_state.dart';
import '../../settings/settings_paths.dart';
import '../../settings/state/settings_state.dart' show whatsappProvider;
import '../../settings/widgets/settings_workspace.dart' show openSettingsPage;

/// The one thing that cannot be undone: connecting the number deletes the phone's WhatsApp account, and the chats go with
/// it. Said while the number is not connected and nobody has brought the chats in or said there are none.
class SaveFirstBanner extends ConsumerWidget {
  const SaveFirstBanner({super.key, this.link = false, this.margin = EdgeInsets.zero});

  /// With the way to the page that brings the chats in, from any page but that one.
  final bool link;

  /// Around it, only while it is there.
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connected = ref.watch(whatsappProvider).value?.status.configured ?? true;
    final open = ref.watch(setupProvider).value?.step(SetupStepId.pastChats)?.open ?? false;
    if (connected || !open) return const SizedBox.shrink();
    return Padding(
      padding: margin,
      child: AppBanner(
        title: 'קודם שומרים את השיחות',
        message: 'כדי לחבר את המספר מוחקים את חשבון הוואטסאפ מהטלפון, והשיחות נמחקות איתו.',
        tone: FeedbackTone.warning,
        actionLabel: link ? 'שמירת השיחות' : null,
        onAction: link ? () => openSettingsPage(context, SettingsPaths.pastChats) : null,
      ),
    );
  }
}
