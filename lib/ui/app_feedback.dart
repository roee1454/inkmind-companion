import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_icons.dart';
import 'pressable.dart';

enum FeedbackTone { neutral, info, success, warning, danger }

IconData _toneIcon(FeedbackTone tone) => switch (tone) {
  FeedbackTone.success => AppIcons.check,
  FeedbackTone.danger => AppIcons.alertCircle,
  FeedbackTone.warning => AppIcons.alertCircle,
  FeedbackTone.info => AppIcons.info,
  FeedbackTone.neutral => AppIcons.info,
};

/// Transient message at the bottom of the screen.
abstract final class AppToast {
  static void show(
    BuildContext context,
    String message, {
    FeedbackTone tone = FeedbackTone.success,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final c = context.colors;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.all(Space.lg),
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: const Duration(seconds: 4),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
          decoration: BoxDecoration(
            color: c.actionPrimary,
            borderRadius: Radii.circular(Radii.md),
          ),
          child: Row(
            children: [
              Icon(_toneIcon(tone), color: c.textOnPrimary),
              const SizedBox(width: Space.md),
              Expanded(
                child: Text(message, style: AppText.bodyMedium.copyWith(color: c.textOnPrimary)),
              ),
              if (actionLabel != null)
                Pressable(
                  borderRadius: Radii.sm,
                  onTap: () {
                    messenger.hideCurrentSnackBar();
                    onAction?.call();
                  },
                  builder: (_, _) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
                    child: Text(
                      actionLabel,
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
    );
  }
}

/// Inline message inside a screen (offline, token expired, takeover active).
class AppBanner extends StatelessWidget {
  const AppBanner({super.key, required this.message, this.tone = FeedbackTone.info});

  final String message;
  final FeedbackTone tone;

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
          Icon(_toneIcon(tone), color: icon),
          const SizedBox(width: Space.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(message, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
            ),
          ),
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

  final IconData icon;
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
            child: Icon(icon, size: 32, color: c.textBrand),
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

/// Grey placeholder that pulses while content loads.
class AppSkeleton extends StatefulWidget {
  const AppSkeleton({super.key, this.width, required this.height, this.radius = 7, this.circle = false});

  const AppSkeleton.line({super.key, this.width = 200}) : height = 14, radius = 7, circle = false;
  const AppSkeleton.circle({super.key, double size = 40}) : width = size, height = size, radius = 0, circle = true;
  const AppSkeleton.block({super.key, this.width, this.height = 96}) : radius = Radii.lg, circle = false;

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(c.bgSubtle, c.borderDefault, Curves.easeInOut.transform(_anim.value)),
          shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: widget.circle ? null : Radii.circular(widget.radius),
        ),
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

enum ProgressTone { primary, accent, neutral }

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
    };
    final h = thick ? 8.0 : 4.0;
    return ClipRRect(
      borderRadius: Radii.circular(h / 2),
      child: SizedBox(
        height: h,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: c.borderDefault)),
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

enum SpinnerSize {
  small(24, 3),
  medium(40, 4),
  large(56, 5);

  const SpinnerSize(this.dimension, this.stroke);
  final double dimension;
  final double stroke;
}

class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = SpinnerSize.small, this.tone = ProgressTone.primary});

  final SpinnerSize size;
  final ProgressTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (tone) {
      ProgressTone.primary => c.actionPrimary,
      ProgressTone.accent => c.actionSecondary,
      ProgressTone.neutral => c.textTertiary,
    };
    return SizedBox.square(
      dimension: size.dimension,
      child: CircularProgressIndicator(
        strokeWidth: size.stroke,
        color: color,
        backgroundColor: c.borderDefault,
      ),
    );
  }
}
