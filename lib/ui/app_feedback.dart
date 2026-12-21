import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_icons.dart';
import 'app_usage.dart' show DataColors, UsageTone;
import 'motion/ink_check.dart';
import 'motion/ink_squiggle.dart';
import 'motion/tactile_toast_wrapper.dart';
import 'pressable.dart';
import 'app_glyph.dart';

enum FeedbackTone { neutral, info, success, warning, danger }

AppGlyph _toneIcon(FeedbackTone tone) => switch (tone) {
  FeedbackTone.success => AppIcons.check,
  FeedbackTone.danger => AppIcons.alertCircle,
  FeedbackTone.warning => AppIcons.alertCircle,
  FeedbackTone.info => AppIcons.info,
  FeedbackTone.neutral => AppIcons.info,
};

/// Transient message at the top edge of the screen, below the status bar. It drops in on a spring and leaves after a
/// few seconds, on a swipe up or sideways (see [TactileToastWrapper]), or when its action is tapped.
///
/// [done] marks an action that matters finishing (a session closed, a payment recorded, an appointment booked): its
/// check writes itself in ink ([InkCheck]) instead of standing there. Keep it for those, so it still means something.
abstract final class AppToast {
  static _ToastHandle? _current;

  static void show(
    BuildContext context,
    String message, {
    FeedbackTone tone = FeedbackTone.success,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
    bool done = false,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _current?.dismiss();
    final handle = _ToastHandle();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastView(
        handle: handle,
        message: message,
        tone: tone,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        done: done && tone == FeedbackTone.success,
        colors: context.colors,
        onGone: () {
          entry.remove();
          if (identical(_current, handle)) _current = null;
        },
      ),
    );
    _current = handle;
    overlay.insert(entry);
  }
}

class _ToastHandle {
  VoidCallback? _dismiss;
  void dismiss() => _dismiss?.call();
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.handle,
    required this.message,
    required this.tone,
    required this.actionLabel,
    required this.onAction,
    required this.duration,
    required this.done,
    required this.colors,
    required this.onGone,
  });

  final _ToastHandle handle;
  final String message;
  final FeedbackTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final bool done;
  final AppColors colors;
  final VoidCallback onGone;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> {
  final _motion = TactileToastController();
  Timer? _timer;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    widget.handle._dismiss = _leave;
    _timer = Timer(widget.duration, _leave);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _leave() {
    if (_leaving || !mounted) return;
    _leaving = true;
    _timer?.cancel();
    _motion.dismiss();
  }

  // A finger on the toast holds it; letting go (when it springs back) starts the clock again.
  void _hold(bool held) {
    _timer?.cancel();
    if (!held && !_leaving) _timer = Timer(widget.duration, _leave);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    final top = MediaQuery.paddingOf(context).top;
    return Positioned(
      top: top + Space.sm,
      left: Space.lg,
      right: Space.lg,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: TactileToastWrapper(
            controller: _motion,
            onHoldChanged: _hold,
            onDismissed: () {
              _leaving = true;
              _timer?.cancel();
              widget.onGone();
            },
            child: Material(
              type: MaterialType.transparency,
              child: Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
                  decoration: BoxDecoration(
                    color: c.actionPrimary,
                    borderRadius: Radii.circular(Radii.md),
                    boxShadow: [BoxShadow(color: const Color(0xFF0A1F4D).withValues(alpha: 0.28), offset: const Offset(0, 6), blurRadius: 18)],
                  ),
                  child: Row(
                    children: [
                      if (widget.done)
                        InkCheck(size: 24, color: c.textOnPrimary)
                      else
                        AppGlyphIcon(_toneIcon(widget.tone), color: c.textOnPrimary),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Text(widget.message, style: AppText.bodyMedium.copyWith(color: c.textOnPrimary)),
                      ),
                      if (widget.actionLabel != null)
                        Pressable(
                          borderRadius: Radii.sm,
                          onTap: () {
                            _leave();
                            widget.onAction?.call();
                          },
                          builder: (_, _) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
                            child: Text(
                              widget.actionLabel!,
                              style: AppText.labelMedium.copyWith(
                                color: c.textOnPrimary,
                                decoration: TextDecoration.underline,
                                decorationColor: c.textOnPrimary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline message inside a screen (offline, token expired, takeover active).
class AppBanner extends StatelessWidget {
  const AppBanner({super.key, required this.message, this.tone = FeedbackTone.info, this.actionLabel, this.onAction});

  final String message;
  final FeedbackTone tone;

  /// One way out, as a small button at the end of the banner (retry, reconnect) instead of a full-width button under it.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color icon) = switch (tone) {
      FeedbackTone.neutral => (c.bgSubtle, c.iconSecondary),
      FeedbackTone.info => (c.bgAccentSubtle, c.textLink),
      FeedbackTone.success => (c.bgSuccessSubtle, c.textSuccess),
      FeedbackTone.warning => (c.bgWarningSubtle, c.textWarning),
      FeedbackTone.danger => (c.bgDangerSubtle, c.textDanger),
    };
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(color: bg, borderRadius: Radii.circular(Radii.md)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppGlyphIcon(_toneIcon(tone), color: icon),
          const SizedBox(width: Space.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(message, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: Space.md),
            AppButton(label: actionLabel!, size: AppButtonSize.small, style: AppButtonStyle.secondary, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final AppGlyph icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(Space.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
            child: AppGlyphIcon(icon, size: 32, color: c.textBrand),
          ),
          const SizedBox(height: Space.md),
          Text(title, textAlign: TextAlign.center, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
          const SizedBox(height: Space.xs),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppText.bodyMedium.copyWith(color: c.textSecondary),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: Space.lg),
            AppButton(label: actionLabel!, onPressed: onAction, size: AppButtonSize.small),
          ],
        ],
      ),
    );
  }
}

/// Placeholder while content loads: a faint ink outline with its colour plate breathing in and out of register under
/// it (2.4 s a breath). Every skeleton on screen breathes together, because they all read the same wall clock. When the
/// device asks for less motion the plate stays in register and only fades.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.width, required this.height, this.radius = 7, this.circle = false});

  const AppSkeleton.line({super.key, this.width = 200}) : height = 14, radius = 7, circle = false;
  const AppSkeleton.circle({super.key, double size = 40}) : width = size, height = size, radius = 0, circle = true;
  const AppSkeleton.block({super.key, this.width, this.height = 96}) : radius = Radii.lg, circle = false;

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  static const breath = Duration(milliseconds: 2400);

  /// How far the plate drifts off register at the out-breath.
  static const drift = 3.0;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this, duration: AppSkeleton.breath);

  @override
  void initState() {
    super.initState();
    // Start where every other skeleton is in its breath, so a list of them moves as one.
    final ms = AppSkeleton.breath.inMilliseconds;
    _anim
      ..value = (DateTime.now().millisecondsSinceEpoch % ms) / ms
      ..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final shape = widget.circle ? BoxShape.circle : BoxShape.rectangle;
    final radius = widget.circle ? null : Radii.circular(widget.radius);
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, _) {
          // 0 with the plate 3 px off register, 1 halfway through the breath with it in register.
          final out = Curves.easeInOut.transform(1 - (2 * _anim.value - 1).abs());
          final d = reduced ? 0.0 : AppSkeleton.drift * (1 - out);
          final plateAlpha = reduced ? 0.35 + 0.25 * out : 0.6;
          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              Transform.translate(
                offset: Offset(d, d),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.brandPlate.withValues(alpha: plateAlpha),
                    shape: shape,
                    borderRadius: radius,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: c.textBrand.withValues(alpha: 0.16), width: 2),
                  shape: shape,
                  borderRadius: radius,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Skeleton shaped like an [AppListRow] with an avatar.
class ListRowSkeleton extends StatelessWidget {
  const ListRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 72,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: Space.lg),
        child: Row(
          children: [
            AppSkeleton.circle(),
            SizedBox(width: Space.md),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSkeleton.line(width: 160),
                SizedBox(height: Space.sm),
                AppSkeleton.line(width: 100),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// [onPrimary] draws on a primary-colored surface, such as a staff message bubble. [warning] and [danger] are the meter
/// colours of a budget that is about to run out or has (the same as [UsageMeter]'s).
enum ProgressTone { primary, accent, neutral, onPrimary, warning, danger }

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.thick = false, this.tone = ProgressTone.primary});

  /// 0 to 1.
  final double value;
  final bool thick;
  final ProgressTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (tone) {
      ProgressTone.primary => c.actionPrimary,
      ProgressTone.accent => c.actionSecondary,
      ProgressTone.neutral => c.textTertiary,
      ProgressTone.onPrimary => c.textOnPrimary,
      ProgressTone.warning => DataColors.usage(context, UsageTone.warn),
      ProgressTone.danger => DataColors.usage(context, UsageTone.over),
    };
    final h = thick ? 8.0 : 4.0;
    return ClipRRect(
      borderRadius: Radii.circular(h / 2),
      child: SizedBox(
        height: h,
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: tone == ProgressTone.onPrimary ? c.textOnPrimary.withValues(alpha: 0.25) : c.borderDefault,
              ),
            ),
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: value.clamp(0, 1),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color, borderRadius: Radii.circular(h / 2)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Segments of a multi-step flow (onboarding, booking): done, current, todo.
class AppStepper extends StatelessWidget {
  const AppStepper({super.key, required this.steps, required this.current});

  final int steps;

  /// 1-based.
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        for (var i = 1; i <= steps; i++) ...[
          if (i > 1) const SizedBox(width: Space.xs),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i < current
                    ? c.actionPrimary
                    : i == current
                    ? c.actionSecondary
                    : c.borderDefault,
                borderRadius: Radii.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The width of the [InkSquiggle] a spinner draws, and its ink width.
enum SpinnerSize {
  small(32, 2.2),
  medium(48, 2.8),
  large(64, 3.4);

  const SpinnerSize(this.dimension, this.stroke);
  final double dimension;
  final double stroke;
}

/// Waiting for something: the hand-drawn squiggle in place of a spinning ring, everywhere in the app.
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = SpinnerSize.small, this.tone = ProgressTone.primary});

  final SpinnerSize size;
  final ProgressTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (tone) {
      ProgressTone.primary => c.textBrand,
      ProgressTone.accent => c.actionSecondary,
      ProgressTone.neutral => c.textTertiary,
      ProgressTone.onPrimary => c.textOnPrimary,
      ProgressTone.warning => DataColors.usage(context, UsageTone.warn),
      ProgressTone.danger => DataColors.usage(context, UsageTone.over),
    };
    return Semantics(
      label: 'טוען',
      child: InkSquiggle(
        width: size.dimension,
        strokeWidth: size.stroke,
        color: color,
        plateColor: tone == ProgressTone.primary ? c.brandPlate : color.withValues(alpha: 0.3),
      ),
    );
  }
}
