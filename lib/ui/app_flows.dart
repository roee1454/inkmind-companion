import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_feedback.dart';
import 'app_icons.dart';
import 'app_usage.dart' show DataColors, UsageTone;
import 'app_glyph.dart';
import 'motion/ink_loading.dart';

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
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                _StageDot(data.state),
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
                  if (data.date.isNotEmpty) Text(data.date, style: context.meta.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The marker of a stage: a check on ink for one that is behind, a dot in a ring for the current one, an empty ring for
/// one still ahead.
class _StageDot extends StatelessWidget {
  const _StageDot(this.state);

  final TimelineState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = state == TimelineState.done;
    final current = state == TimelineState.current;
    return Container(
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
          ? AppGlyphIcon(AppIcons.check, size: 16, color: c.textOnPrimary)
          : current
          ? Container(width: 8, height: 8, decoration: BoxDecoration(color: c.actionSecondary, shape: BoxShape.circle))
          : null,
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

/// The same stages across the top of a page on a computer: one line, a marker and a name for each. Only the current
/// stage carries its date ([TimelineStepData.date]); the check says enough for the ones behind it, and there is nothing
/// to say about the ones ahead.
class StageTrack extends StatelessWidget {
  const StageTrack({super.key, required this.steps});

  final List<TimelineStepData> steps;

  /// Under this width a stage's share is too small for its name, and only the current one says it.
  static const double _namesFrom = 520;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _track(context, names: box.maxWidth >= _namesFrom));

  Widget _track(BuildContext context, {required bool names}) {
    final c = context.colors;
    // Half a connector on each side of a marker, so it stands over the middle of its name whatever the name's length.
    Widget line(bool show, bool done) => Expanded(child: show ? Container(height: 2, color: done ? c.actionPrimary : c.borderDefault) : const SizedBox());
    Widget words(TimelineStepData s) {
      final current = s.state == TimelineState.current;
      return Column(
        children: [
          Text(
            s.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: (current ? AppText.labelSmall : AppText.caption).copyWith(
              color: current ? c.textPrimary : s.state == TimelineState.done ? c.textSecondary : c.textTertiary,
            ),
          ),
          if (current)
            Text(s.date, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: context.meta.copyWith(color: c.textSecondary)),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, s) in steps.indexed)
          Expanded(
            child: Semantics(
              container: true,
              label: '${s.label}, ${s.date}',
              excludeSemantics: true,
              child: Column(
                children: [
                  Row(
                    children: [
                      line(i > 0, s.state != TimelineState.upcoming),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: _TrackDot(s.state)),
                      line(i < steps.length - 1, s.state == TimelineState.done),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (names)
                    Padding(padding: const EdgeInsets.symmetric(horizontal: Space.xxs), child: words(s))
                  else if (s.state == TimelineState.current)
                    // The one name there is may be wider than its share of the row.
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(32),
                      child: OverflowBox(maxWidth: 160, alignment: Alignment.topCenter, child: words(s)),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A stage of a [StageTrack]: a full mark once it is done, a ring where the project stands, an empty one ahead.
class _TrackDot extends StatelessWidget {
  const _TrackDot(this.state);

  final TimelineState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = state == TimelineState.done;
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? c.actionPrimary : null,
        border: done ? null : Border.all(color: state == TimelineState.current ? c.actionPrimary : c.borderDefault, width: state == TimelineState.current ? 6 : Strokes.thick),
      ),
      child: done ? AppGlyphIcon(AppIcons.check, size: 14, color: c.textOnPrimary) : null,
    );
  }
}

/// Three drops of ink: a quiet "working" marker for inline loading. Each in turn swells into a drip and lets a small
/// drop fall (the drips hang below the widget's own height). They stand still with [animate] off or when the device
/// asks for less motion. In the look without ink they are three plain dots that take turns to fade.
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
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Drops take longer than fading dots.
    final round = Duration(milliseconds: DisplayScope.of(context).components.hasInk ? 1500 : 1000);
    if (_anim.duration == round && _anim.isAnimating) return;
    _anim.duration = round;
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
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (!DisplayScope.of(context).components.hasInk) {
      return AnimatedBuilder(
        animation: _anim,
        builder: (_, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: Space.xs),
              Opacity(
                opacity: widget.animate && !reduced ? 0.3 + 0.7 * (math.sin(2 * math.pi * (_anim.value - i / 3)) + 1) / 2 : 1,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              ),
            ],
          ],
        ),
      );
    }
    return SizedBox(
      width: widget.size * 3 + Space.xs * 2,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, _) => CustomPaint(
          painter: InkDotsPainter(
            dot: widget.size,
            gap: Space.xs,
            color: color,
            phase: widget.animate && !reduced ? _anim.value : null,
            rtl: rtl,
          ),
        ),
      ),
    );
  }
}
