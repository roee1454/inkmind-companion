import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/settings_paths.dart';
import '../../settings/widgets/settings_workspace.dart';
import '../data/setup_repository.dart';
import '../logic/setup_steps.dart';
import '../state/setup_state.dart';

/// Opens the page that sets [id]: a settings page beside the list on a computer, the team or closures page as they open
/// from the navigation.
void openSetupStep(BuildContext context, SetupStepId id) {
  final path = id.info.path;
  path.startsWith(SettingsPaths.home) ? openSettingsPage(context, path) : context.push(path);
}

/// Opens the setup in the settings: where the strip and the home panel lead. A computer has a page for it, a phone the list
/// with "only what is missing" on.
void openSetupInSettings(BuildContext context, WidgetRef ref) {
  if (AppMotion.isWide(context)) return context.go(SettingsPaths.setup);
  ref.read(missingOnlyProvider.notifier).set(true);
  context.go(Paths.settings);
}

/// The one way to the settings from the main pages while the bot cannot book: a strip under the top bar of the
/// conversations, the calendar and the projects. It has no close button, because without stage 1 the bot does not work.
/// It goes away by itself once stage 1 is done; from then on only the count on "More" and "Settings" remains.
class StudioSetupStrip extends ConsumerWidget {
  const StudioSetupStrip({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(visibleSetupProvider);
    if (setup == null || setup.botReady) return const SizedBox.shrink();
    final missing = setup.openIn(1);
    return Padding(
      padding: padding,
      child: SetupStrip(
        title: 'הבוט עוד לא קובע תורים',
        // A phone has room for how many, a computer for which.
        detail: MediaQuery.sizeOf(context).width < Breakpoints.desktop
            ? (missing.length == 1 ? 'חסר צעד אחד' : 'חסרים ${missing.length} צעדים')
            : 'חסר: ${missing.map((s) => s.id.info.title).join(', ')}',
        onTap: () => openSetupInSettings(context, ref),
      ),
    );
  }
}

/// How many steps the badge on "More" and "Settings" counts: what is open in the current stage. Null when nothing is.
final setupBadgeCountProvider = Provider<int?>((ref) {
  final setup = ref.watch(visibleSetupProvider);
  final stage = setup?.stage;
  if (setup == null || stage == null) return null;
  final n = setup.openIn(stage).length;
  return n == 0 ? null : n;
});

/// The setup on the home page of a computer: the stages, where the studio is, and the way to the settings.
class SetupHomePanel extends ConsumerWidget {
  const SetupHomePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(visibleSetupProvider);
    final stage = setup?.stage;
    if (setup == null || stage == null) return const SizedBox.shrink();
    final c = context.colors;
    final open = setup.openIn(stage);
    return AppPanel(
      title: 'הכנת הסטודיו',
      actionLabel: 'להגדרות',
      onAction: () => openSetupInSettings(context, ref),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.xxs, DeskSizes.edge, Space.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.sm,
          children: [
            StageStepper(labels: setupStageNames.values.toList(), current: stage),
            Text(
              'חסר בהגדרות: ${open.map((s) => s.id.info.title).join(', ')}.',
              textAlign: TextAlign.center,
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
