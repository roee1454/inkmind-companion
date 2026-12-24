import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_line.dart';
import '../data/setup_repository.dart';
import '../logic/setup_steps.dart';
import '../state/setup_state.dart';
import 'setup_card.dart' show SetupStepMark;
import 'setup_strip.dart' show openSetupStep;

/// The setup as a page of its own on a computer: the three stages one under the other. The current one is open with a line
/// on what each step is for; the others open on a click. Skipped steps wait at the end, still one click away.
class SetupStages extends ConsumerStatefulWidget {
  const SetupStages({super.key, required this.setup});

  final StudioSetup setup;

  @override
  ConsumerState<SetupStages> createState() => _SetupStagesState();
}

class _SetupStagesState extends ConsumerState<SetupStages> {
  final _unfolded = <int>{};

  Future<void> _skip(SetupStepId id) async {
    try {
      await ref.read(setupProvider.notifier).skip(id);
    } on AppError catch (e) {
      if (mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final setup = widget.setup;
    final line = Container(height: 1, margin: const EdgeInsets.symmetric(vertical: 10), color: context.colors.borderDefault);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final stage in setupStageNames.keys) ...[
          if (stage > 1) line,
          _StageHeader(
            stage: stage,
            missing: setup.openIn(stage).length,
            current: stage == setup.stage,
            open: stage == setup.stage || _unfolded.contains(stage),
            onTap: stage == setup.stage ? null : () => setState(() => _unfolded.contains(stage) ? _unfolded.remove(stage) : _unfolded.add(stage)),
          ),
          if (stage == setup.stage || _unfolded.contains(stage)) _steps([for (final s in setup.ofStage(stage)) if (!s.dismissed) s]),
        ],
        if (setup.skipped.isNotEmpty) ...[
          line,
          const SizedBox(height: Space.sm),
          const SectionHeader(title: 'דילגת עליהם'),
          _steps(setup.skipped),
        ],
      ],
    );
  }

  Widget _steps(List<SetupStepState> steps) => Column(
    children: [
      for (final (i, s) in steps.indexed) ...[
        if (i > 0) Container(height: 1, margin: const EdgeInsetsDirectional.only(start: 48), color: context.colors.borderHair),
        SettingsLine(
          title: s.id.info.title,
          note: s.done ? null : s.id.info.why,
          quiet: s.done,
          leading: Container(
            width: 36,
            height: 36,
            decoration: s.done ? null : BoxDecoration(color: context.colors.bgAccentSubtle, borderRadius: Radii.circular(Radii.md)),
            child: SetupStepMark(s.id, done: s.done),
          ),
          state: s.done ? SettingsLineValue(s.id.info.doneLabel) : null,
          control: !s.open || s.stage == 1 ? null : AppButton(label: 'דילוג', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: () => _skip(s.id)),
          onTap: () => openSetupStep(context, s.id),
        ),
      ],
    ],
  );
}

class _StageHeader extends StatelessWidget {
  const _StageHeader({required this.stage, required this.missing, required this.current, required this.open, this.onTap});

  final int stage;
  final int missing;
  final bool current;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = missing == 0;
    final (Color bg, Color fg) = done
        ? (c.bgSuccessSubtle, c.textSuccess)
        : current
        ? (c.actionPrimary, c.textOnPrimary)
        : (c.bgSubtle, c.textSecondary);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(setupStageNames[stage]!, style: AppText.titleSmall.copyWith(color: c.textBrand)),
        ),
        if (!done) Text(setupStageWhy[stage]!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
      ],
    );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: done ? AppGlyphIcon(AppIcons.check, size: 18, color: fg) : Text('$stage', style: AppText.labelLarge.copyWith(color: fg, height: 1)),
            ),
            const SizedBox(width: Space.md),
            Expanded(child: words),
            const SizedBox(width: Space.lg),
            SettingsLineValue(done ? 'הושלם' : missing == 1 ? 'חסר אחד' : 'חסרים $missing'),
            if (onTap != null) ...[const SizedBox(width: Space.sm), AppGlyphIcon(open ? AppIcons.chevronUp : AppIcons.chevronDown, size: 20, color: c.iconSecondary)],
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      expanded: open,
      child: Pressable(onTap: onTap, borderRadius: Radii.sm, motion: PressMotion.none, builder: (_, _) => row),
    );
  }
}

/// The stages while they load: their three headers.
class SetupStagesSkeleton extends StatelessWidget {
  const SetupStagesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SettingsColumn(
    child: Padding(
      padding: const EdgeInsets.only(top: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.xxl,
        children: [
          for (final width in [220.0, 260.0, 200.0])
            Row(
              children: [
                const AppSkeleton.circle(size: 36),
                const SizedBox(width: Space.md),
                AppSkeleton.line(width: width),
              ],
            ),
        ],
      ),
    ),
  );
}
