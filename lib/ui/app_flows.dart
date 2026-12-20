import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_feedback.dart';
import 'app_icons.dart';
import 'app_usage.dart' show DataColors, UsageTone;
import 'pressable.dart';

enum TimelineState { done, current, upcoming }

class TimelineStepData {
  const TimelineStepData({required this.label, required this.date, required this.state});

  final String label;

  /// "12.11", or "בהמשך" for what has not happened yet.
  final String date;
  final TimelineState state;
}

/// One stage in a vertical history: a marker, a connector to the next stage,
/// a label and a date.
class TimelineStep extends StatelessWidget {
  const TimelineStep({super.key, required this.data, this.last = false});

  final TimelineStepData data;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = data.state == TimelineState.done;
    final current = data.state == TimelineState.current;
    final Widget dot = Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? c.actionPrimary
            : current
            ? c.bgAccentSubtle
            : c.bgSurface,
        border: done
            ? null
            : Border.all(color: current ? c.borderFocus : c.borderStrong, width: Strokes.thick),
      ),
      child: done
          ? Icon(AppIcons.check, size: 16, color: c.textOnPrimary)
          : current
          ? Container(width: 8, height: 8, decoration: BoxDecoration(color: c.actionSecondary, shape: BoxShape.circle))
          : null,
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                dot,
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: Space.xs),
                      color: done ? c.actionPrimary : c.borderDefault,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.label,
                    style: AppText.bodyMedium.copyWith(
                      color: data.state == TimelineState.upcoming ? c.textTertiary : c.textPrimary,
                      fontWeight: current ? FontWeight.w600 : null,
                    ),
                  ),
                  Text(data.date, style: AppText.caption.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A project's stages in order, done first, then the current one, then those
/// still ahead.
class StageTimeline extends StatelessWidget {
  const StageTimeline({super.key, required this.steps});

  final List<TimelineStepData> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) TimelineStep(data: steps[i], last: i == steps.length - 1),
        ],
      ),
    );
  }
}

/// Row of the setup checklist: icon in a circle, title, description.
class ChecklistItem extends StatelessWidget {
  const ChecklistItem({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.done = false,
    this.onTap,
    this.onSkip,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool done;
  final VoidCallback? onTap;

  /// Offers a "skip" next to an item that is not done; null hides it.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: done ? null : onTap,
      borderRadius: Radii.md,
      semanticLabel: title,
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.all(Space.sm),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : Colors.transparent,
          borderRadius: Radii.circular(Radii.md),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: done ? c.bgSuccessSubtle : c.bgSubtle, shape: BoxShape.circle),
              child: Icon(done ? AppIcons.check : icon, color: done ? c.textSuccess : c.iconPrimary),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.labelLarge.copyWith(
                      color: done ? c.textSecondary : c.textPrimary,
                      height: 1.375,
                    ),
                  ),
                  Text(
                    done ? 'הושלם' : description,
                    style: AppText.bodySmall.copyWith(color: done ? c.textSuccess : c.textSecondary),
                  ),
                ],
              ),
            ),
            if (!done && onSkip != null)
              Pressable(
                onTap: onSkip,
                borderRadius: Radii.full,
                semanticLabel: 'דילוג על $title',
                builder: (_, _) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
                  child: Text('דלגו', style: AppText.labelSmall.copyWith(color: c.textSecondary)),
                ),
              ),
            if (!done) Icon(AppIcons.forward, color: c.iconSecondary),
          ],
        ),
      ),
    );
  }
}

class ChecklistEntry {
  const ChecklistEntry({required this.icon, required this.title, required this.description, this.done = false, this.onTap, this.onSkip});

  final IconData icon;
  final String title;
  final String description;
  final bool done;
  final VoidCallback? onTap;
  final VoidCallback? onSkip;
}

class ChecklistSection {
  const ChecklistSection(this.title, this.entries);

  final String title;
  final List<ChecklistEntry> entries;
}

/// Onboarding card that tracks what is left to set up. Collapsible; offers to
/// hide itself once the owner has seen it.
class SetupChecklist extends StatelessWidget {
  const SetupChecklist({
    super.key,
    required this.title,
    required this.sections,
    required this.expanded,
    required this.onToggle,
    this.onDismiss,
    this.dismissLabel = 'אל תציגו שוב',
  });

  final String title;
  final List<ChecklistSection> sections;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback? onDismiss;
  final String dismissLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final all = sections.expand((s) => s.entries).toList();
    final doneCount = all.where((e) => e.done).length;
    final allDone = doneCount == all.length;
    final subtitle = allDone ? 'הכל מוכן. הסטודיו מוכן לקבל לקוחות.' : '$doneCount מתוך ${all.length} הושלמו';
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
                    Text(subtitle, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              Pressable(
                onTap: onToggle,
                borderRadius: Radii.full,
                semanticLabel: expanded ? 'כיווץ' : 'הרחבה',
                builder: (_, _) => Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: c.bgSubtle, shape: BoxShape.circle),
                  child: Icon(expanded ? AppIcons.chevronUp : AppIcons.chevronDown, color: c.iconPrimary),
                ),
              ),
            ],
          ),
          AppProgressBar(value: all.isEmpty ? 1 : doneCount / all.length, thick: true, tone: ProgressTone.accent),
          if (expanded)
            for (var i = 0; i < sections.length; i++) ...[
              if (i > 0) Container(height: 1, color: c.borderDefault),
              Text(sections[i].title, style: AppText.labelSmall.copyWith(color: c.textSecondary)),
              for (final e in sections[i].entries)
                ChecklistItem(icon: e.icon, title: e.title, description: e.description, done: e.done, onTap: e.onTap, onSkip: e.onSkip),
            ],
          if (expanded && onDismiss != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: dismissLabel,
                onPressed: onDismiss,
                style: AppButtonStyle.tertiary,
                size: AppButtonSize.small,
              ),
            ),
        ],
      ),
    );
  }
}

/// Three dots: a quiet "working" marker for inline loading.
class AppDots extends StatefulWidget {
  const AppDots({super.key, this.size = 8, this.tone = ProgressTone.primary, this.animate = true});

  final double size;
  final ProgressTone tone;
  final bool animate;

  @override
  State<AppDots> createState() => _AppDotsState();
}

class _AppDotsState extends State<AppDots> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _anim.repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (widget.tone) {
      ProgressTone.primary => c.actionPrimary,
      ProgressTone.accent => c.actionSecondary,
      ProgressTone.neutral => c.textTertiary,
      ProgressTone.onPrimary => c.textOnPrimary,
      ProgressTone.warning => DataColors.usage(context, UsageTone.warn),
      ProgressTone.danger => DataColors.usage(context, UsageTone.over),
    };
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: Space.xs),
            Opacity(
              opacity: widget.animate ? 0.3 + 0.7 * (math.sin(2 * math.pi * (_anim.value - i / 3)) + 1) / 2 : 1,
              child: Container(width: widget.size, height: widget.size, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            ),
          ],
        ],
      ),
    );
  }
}
