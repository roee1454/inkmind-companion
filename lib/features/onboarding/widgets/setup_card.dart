import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart';
import '../data/setup_repository.dart';
import '../logic/setup_steps.dart';
import '../state/setup_state.dart';
import 'setup_strip.dart';

/// The top of the settings list for whoever sets the studio up: the three stages, where the studio is, and the switch
/// that turns the list into "only what is missing". Gone once everything is done and the studio hid it.
class SetupCard extends ConsumerWidget {
  const SetupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(visibleSetupProvider);
    final stage = setup?.stage;
    if (setup == null || stage == null) return const SizedBox.shrink();
    final c = context.colors;
    final missingOnly = ref.watch(missingOnlyProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
      child: Container(
        padding: EdgeInsets.fromLTRB(context.groupInset, Space.md, context.groupInset, Space.sm),
        decoration: settingsPanel(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('הכנת הסטודיו', style: AppText.titleSmall.copyWith(color: context.onPhone ? c.textBrand : c.textPrimary)),
                ),
                if (setup.botReady)
                  AppButton(
                    label: 'הסתרה',
                    style: AppButtonStyle.tertiary,
                    size: AppButtonSize.small,
                    onPressed: () => ref.read(setupProvider.notifier).hide(),
                  )
                else
                  Text(
                    '${setup.doneCount} מתוך ${setup.steps.length}',
                    style: context.under.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
            const SizedBox(height: Space.md),
            StageStepper(labels: setupStageNames.values.toList(), current: stage),
            const SizedBox(height: Space.md),
            Text(
              setupLeft(setup, stage),
              style: context.under.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: Space.sm),
            Container(height: 1, color: c.borderDefault),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text('רק מה שחסר', style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
                  ),
                  AppSwitch(
                    value: missingOnly,
                    onChanged: ref.read(missingOnlyProvider.notifier).set,
                    semanticLabel: 'רק מה שחסר',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Which stage the studio is in and how much of it is left.
String setupLeft(StudioSetup setup, int stage) {
  final open = setup.openIn(stage).length;
  return open == 1 ? 'שלב $stage: נשאר צעד אחד' : 'שלב $stage: נשארו $open צעדים';
}

/// The mark of a step: its brand or icon, or a check when it is done.
class SetupStepMark extends StatelessWidget {
  const SetupStepMark(this.id, {super.key, this.done = false});

  final SetupStepId id;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final info = id.info;
    if (done) return AppGlyphIcon(AppIcons.check, size: 20, color: c.textSuccess);
    if (info.brandAsset != null) {
      return Center(child: SvgPicture.asset(info.brandAsset!, width: 20, height: 20, semanticsLabel: info.title));
    }
    return AppGlyphIcon(info.icon!, size: 20, color: context.onCard ? c.textBrand : c.iconSecondary);
  }
}

/// The settings list with "only what is missing" on: one panel per stage. The current stage is open with a line on what
/// each step is for; the others are folded and open on a tap. Skipped steps wait at the bottom, still one tap away.
class SetupStageList extends ConsumerStatefulWidget {
  const SetupStageList({super.key});

  @override
  ConsumerState<SetupStageList> createState() => _SetupStageListState();
}

class _SetupStageListState extends ConsumerState<SetupStageList> {
  final _unfolded = <int>{};

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(visibleSetupProvider);
    final current = setup?.stage;
    if (setup == null || current == null) return const SizedBox.shrink();
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final stage in setupStageNames.keys)
          SettingsGroup(
            margin: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
            children: [
              _StageHeader(
                stage: stage,
                open: setup.openIn(stage).length,
                current: current,
                unfolded: stage == current || _unfolded.contains(stage),
                onTap: stage == current
                    ? null
                    : () => setState(() => _unfolded.contains(stage) ? _unfolded.remove(stage) : _unfolded.add(stage)),
              ),
              if (stage == current || _unfolded.contains(stage))
                for (final s in setup.ofStage(stage).where((s) => !s.dismissed)) _StepRow(s),
            ],
          ),
        if (setup.skipped.isNotEmpty)
          SettingsGroup(title: 'דילגת עליהם', children: [for (final s in setup.skipped) _StepRow(s)]),
        if (!context.onPhone) Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          child: Text(
            'כל ההגדרות מופיעות כשמכבים את "רק מה שחסר".',
            textAlign: TextAlign.center,
            style: context.under.copyWith(color: c.textTertiary),
          ),
        ),
      ],
    );
  }
}

class _StageHeader extends StatelessWidget {
  const _StageHeader({
    required this.stage,
    required this.open,
    required this.current,
    required this.unfolded,
    this.onTap,
  });

  final int stage;
  final int open;
  final int current;
  final bool unfolded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = stage < current && open == 0;
    final (Color bg, Color fg) = done
        ? (c.bgSuccessSubtle, c.textSuccess)
        : stage == current
        ? (c.actionPrimary, c.textOnPrimary)
        : (c.bgSubtle, c.textSecondary);
    return AppListRow(
      title: setupStageNames[stage]!,
      subtitle: done
          ? 'הושלם'
          : context.onPhone
          ? (open == 1 ? 'חסר אחד' : 'חסרים $open')
          : '${open == 1 ? 'חסר אחד' : 'חסרים $open'} · ${setupStageWhy[stage]}',
      subtitleMaxLines: 2,
      showDivider: false,
      onTap: onTap,
      leading: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: done
            ? AppGlyphIcon(AppIcons.check, size: Sizes.iconSm, color: fg)
            : Text('$stage', style: AppText.labelMedium.copyWith(color: fg, height: 1)),
      ),
      trailing: onTap == null
          ? null
          : AppGlyphIcon(unfolded ? AppIcons.chevronUp : AppIcons.chevronDown, color: c.iconSecondary),
    );
  }
}

class _StepRow extends ConsumerWidget {
  const _StepRow(this.step);

  final SetupStepState step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = step.id.info;
    return SettingsNavRow(
      leading: SetupStepMark(step.id, done: step.done),
      title: info.title,
      subtitle: step.done ? null : info.why,
      subtitleMaxLines: 2,
      status: step.done
          ? SettingsStateText(info.doneLabel)
          : step.stage > 1 && !step.dismissed
          ? AppButton(
              label: 'דילוג',
              style: AppButtonStyle.tertiary,
              size: AppButtonSize.small,
              onPressed: () => ref.read(setupProvider.notifier).skip(step.id),
            )
          : null,
      onTap: () => openSetupStep(context, step.id),
    );
  }
}

/// The badge a settings row carries while a step it opens is not done: the stage of the earliest such step.
Widget? setupStageBadge(StudioSetup? setup, Iterable<SetupStepId> ids) {
  if (setup == null) return null;
  final open = [for (final id in ids) ?setup.step(id)].where((s) => s.open).toList();
  if (open.isEmpty) return null;
  final stage = open.map((s) => s.stage).reduce((a, b) => a < b ? a : b);
  return StatusBadge(label: 'שלב $stage', tone: setupStageTone(stage), dot: false);
}

/// At the top of a page that sets a step that is still open: which stage it is in and why it matters, and the way to the
/// next open step of that stage, so stage 1 is done in one go without going back to the list.
class SetupPageContext extends ConsumerWidget {
  const SetupPageContext({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(visibleSetupProvider);
    if (setup == null) return const SizedBox.shrink();
    final here = [for (final id in setupStepsAt(path)) ?setup.step(id)].where((s) => s.open).toList();
    if (here.isEmpty) return const SizedBox.shrink();
    final first = here.reduce((a, b) => a.stage <= b.stage ? a : b);
    final next = [
      for (final s in setup.openIn(first.stage))
        if (!here.contains(s)) s,
    ].firstOrNull;
    if (context.onDesk) return _desk(context, first.stage, here, next);
    final c = context.colors;
    final (Color bg, Color fg) = statusToneColors(c, setupStageTone(first.stage));
    // A phone has one line, and only when there is somewhere to go on to.
    if (context.onPhone) {
      if (next == null) return const SizedBox.shrink();
      return Pressable(
        onTap: () => openSetupStep(context, next.id),
        semanticLabel: 'הצעד הבא בהכנת הסטודיו: ${next.id.info.title}',
        builder: (_, _) => Container(
          margin: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
          padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 10),
          decoration: BoxDecoration(color: bg, borderRadius: Radii.circular(Radii.md)),
          child: Row(
            children: [
              Expanded(
                child: Text('הצעד הבא: ${next.id.info.title}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: fg)),
              ),
              AppGlyphIcon(AppIcons.forward, size: 18, color: fg),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(Space.md, Space.md, Space.md, Space.sm),
        decoration: BoxDecoration(color: bg, borderRadius: Radii.circular(Radii.lg)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('שלב ${first.stage} · ${setupStageNames[first.stage]}', style: AppText.labelLarge.copyWith(color: fg)),
            if (!context.onPhone) for (final s in here)
              Padding(
                padding: const EdgeInsets.only(top: Space.xxs),
                child: Text(
                  _why(here, s),
                  style: AppText.bodySmall.copyWith(color: fg),
                ),
              ),
            if (next != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppButton(
                  label: 'הצעד הבא: ${next.id.info.title}',
                  style: AppButtonStyle.tertiary,
                  size: AppButtonSize.small,
                  onPressed: () => openSetupStep(context, next.id),
                ),
              )
            else
              const SizedBox(height: Space.xs),
          ],
        ),
      ),
    );
  }

  static String _why(List<SetupStepState> here, SetupStepState s) => here.length > 1 ? '${s.id.info.title}: ${s.id.info.why}' : s.id.info.why;

  /// On a computer: a strip in the page's column, with the way on at its end, or under the words in a narrow card.
  Widget _desk(BuildContext context, int stage, List<SetupStepState> here, SetupStepState? next) {
    final c = context.colors;
    final (Color bg, Color fg) = stage == 1 ? (c.bgWarningSubtle, c.textWarning) : (c.bgAccentSubtle, c.textPrimary);
    final way = next == null ? null : AppLinkText('הצעד הבא: ${next.id.info.title}', onTap: () => openSetupStep(context, next.id));
    return Padding(
      // Straight on the page's ground it is as wide as the cards under it.
      padding: context.onCard ? const EdgeInsets.fromLTRB(DeskSizes.edge, Space.sm, DeskSizes.edge, Space.md) : const EdgeInsets.only(bottom: DeskSizes.gap),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
        decoration: BoxDecoration(color: bg, borderRadius: Radii.circular(Radii.lg)),
        child: LayoutBuilder(
          builder: (context, box) {
            final beside = box.maxWidth >= 480;
            return Row(
              crossAxisAlignment: beside ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                AppGlyphIcon(here.first.id.info.icon ?? AppIcons.plug, size: 22, color: fg),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('שלב $stage · ${setupStageNames[stage]}', style: AppText.labelLarge.copyWith(color: fg, height: 1.375)),
                      for (final s in here) Text(_why(here, s), style: AppText.bodySmall.copyWith(color: fg)),
                      if (way != null && !beside) Padding(padding: const EdgeInsets.only(top: Space.sm), child: way),
                    ],
                  ),
                ),
                if (way != null && beside) ...[const SizedBox(width: Space.lg), way],
              ],
            );
          },
        ),
      ),
    );
  }
}
