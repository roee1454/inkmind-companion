import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_desk.dart';
import 'app_icons.dart';
import 'app_link.dart';
import 'app_phone.dart';
import 'app_list.dart' show FlushRows;
import 'app_usage.dart' show DataColors, UsageTone;
import 'motion/ink_bar.dart';
import 'motion/ink_check.dart';
import 'motion/ink_loading.dart';
import 'motion/ink_soft.dart' show inkFlows;
import 'motion/ink_squiggle.dart';
import 'motion/ink_toast.dart';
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

/// Transient message at the top edge of the screen, below the status bar; on a computer at the bottom, in the corner away
/// from the menu, as wide as its words and red for a failure. It drops in on a spring and leaves after a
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
    final overlay = Navigator.maybeOf(context, rootNavigator: true)?.overlay ?? Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _current?.dismiss();
    final handle = _ToastHandle();
    // Read now: the toast outlives the sheet or page that showed it, and that context is gone when the overlay rebuilds.
    final colors = context.colors;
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
        colors: colors,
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
  final _ink = InkToastController();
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
    if (!_ink.leave()) _motion.dismiss();
  }

  void _gone() {
    _leaving = true;
    _timer?.cancel();
    widget.onGone();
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
    final flows = inkFlows(context);
    final desk = context.onDesk;
    final danger = desk && widget.tone == FeedbackTone.danger;
    final fg = danger ? c.textOnDanger : c.textOnPrimary;
    return Positioned(
      top: desk ? null : top + Space.sm,
      bottom: desk ? 28 : null,
      left: desk ? Space.xxl : Space.lg,
      right: desk ? Space.xxl : Space.lg,
      child: Align(
        alignment: desk ? Alignment.bottomLeft : Alignment.topCenter,
        // In the corner it takes its own height only; the page above it stays free.
        heightFactor: desk ? 1 : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: desk ? 480 : 560),
          child: TactileToastWrapper(
            controller: _motion,
            fromBelow: desk,
            onHoldChanged: _hold,
            dropsIn: !flows,
            onDismissed: _gone,
            child: Material(
              type: MaterialType.transparency,
              child: Semantics(
                liveRegion: true,
                child: ToastCard(
                  controller: _ink,
                  onGone: _gone,
                  danger: danger,
                  child: Row(
                    mainAxisSize: desk ? MainAxisSize.min : MainAxisSize.max,
                    children: [
                      if (widget.done)
                        InkCheck(size: desk ? 20 : 24, color: fg)
                      else
                        AppGlyphIcon(_toneIcon(widget.tone), size: desk ? 20 : Sizes.iconMd, color: fg),
                      SizedBox(width: desk ? 10 : Space.md),
                      Flexible(
                        fit: desk ? FlexFit.loose : FlexFit.tight,
                        child: Text(widget.message, style: AppText.bodyMedium.copyWith(color: fg)),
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
                                color: fg,
                                decoration: TextDecoration.underline,
                                decorationColor: fg,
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

/// The surface of a toast, for the content of one: a plain filled box, or a drop that spreads into one where the ink
/// moves ([InkToastCard]).
class ToastCard extends StatelessWidget {
  const ToastCard({super.key, required this.child, this.controller, this.onGone, this.above, this.danger = false});

  final Widget child;
  final InkToastController? controller;
  final VoidCallback? onGone;
  final double? above;

  /// Something failed: red instead of the brand's ink.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shadow = BoxShadow(color: const Color(0xFF0A1F4D).withValues(alpha: 0.28), offset: const Offset(0, 6), blurRadius: 18);
    final desk = context.onDesk;
    final color = danger ? c.actionDanger : c.actionPrimary;
    final radius = desk ? 24.0 : Radii.md;
    final content = Padding(padding: desk ? const EdgeInsets.symmetric(horizontal: 18, vertical: 12) : const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14), child: child);
    if (inkFlows(context)) {
      return InkToastCard(color: color, radius: radius, shadow: shadow, controller: controller, onGone: onGone, above: above, fromBelow: desk && above == null, child: content);
    }
    return DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: Radii.circular(radius), boxShadow: [shadow]),
      child: content,
    );
  }
}

/// Inline message inside a screen (offline, token expired, takeover active).
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.tone = FeedbackTone.info,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.wraps = false,
    this.quiet = false,
    this.primary = false,
    this.onClose,
  });

  final String message;
  final FeedbackTone tone;

  /// A short line above the message that names what the banner is about ("לקוח מושחר").
  final String? title;

  /// In place of the tone's own icon, when the subject has a sign of its own.
  final AppGlyph? icon;

  /// The way out as a link instead of a button, for a note on a page that has a main action of its own: the two must not
  /// compete.
  final bool quiet;

  /// One way out, as a small button at the end of the banner (retry, reconnect) instead of a full-width button under it.
  final String? actionLabel;

  /// Null shows the button switched off (it is being done).
  final VoidCallback? onAction;
  final AppGlyph? actionIcon;

  /// For a button with a long name: in a narrow place it goes under the message, which would else have no room.
  final bool wraps;

  static const double _narrow = 420;

  /// The action is what the banner is there for (turning something on) and not a way back: its button is filled.
  final bool primary;

  /// For an offer that can be put away: a close button at the very end.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => wraps && actionLabel != null
      ? LayoutBuilder(builder: (context, box) => _banner(context, under: box.maxWidth < _narrow))
      : _banner(context);

  Widget _banner(BuildContext context, {bool under = false}) {
    final c = context.colors;
    final (Color bg, Color icon) = switch (tone) {
      FeedbackTone.neutral => (c.bgSubtle, c.iconSecondary),
      FeedbackTone.info => (c.bgAccentSubtle, c.textLink),
      FeedbackTone.success => (c.bgSuccessSubtle, c.textSuccess),
      FeedbackTone.warning => (c.bgWarningSubtle, c.textWarning),
      FeedbackTone.danger => (c.bgDangerSubtle, c.textDanger),
    };
    // On a computer the words carry the tone too, and a single line stands in the middle of its band.
    final desk = context.onDesk;
    final words = desk && (tone == FeedbackTone.warning || tone == FeedbackTone.danger || tone == FeedbackTone.success) ? icon : c.textPrimary;
    final way = actionLabel == null
        ? null
        : quiet
        ? AppLinkText(actionLabel!, onTap: onAction)
        : AppButton(label: actionLabel!, icon: actionIcon, size: AppButtonSize.small, style: primary ? AppButtonStyle.primary : AppButtonStyle.secondary, onPressed: onAction);
    return Container(
      padding: desk ? const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md) : const EdgeInsets.all(Space.md),
      decoration: context.onPhone && tone == FeedbackTone.neutral ? phoneCard(context, radius: Radii.lg) : BoxDecoration(color: bg, borderRadius: Radii.circular(desk || context.onPhone ? Radii.lg : Radii.md)),
      child: Row(
        crossAxisAlignment: under
            ? CrossAxisAlignment.start
            : quiet || desk ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          AppGlyphIcon(this.icon ?? _toneIcon(tone), color: icon),
          const SizedBox(width: Space.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: desk ? 0 : 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) Text(title!, style: AppText.labelMedium.copyWith(color: words)),
                  Text(message, style: context.under.copyWith(color: words)),
                  if (way != null && under) Padding(padding: const EdgeInsets.only(top: 10), child: way),
                ],
              ),
            ),
          ),
          if (way != null && !under) ...[const SizedBox(width: Space.md), way],
          if (onClose != null) ...[const SizedBox(width: Space.sm), AppIconButton(icon: AppIcons.close, semanticLabel: 'הסתרה', onPressed: onClose)],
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
    this.actionIcon,
    this.onAction,
    this.secondLabel,
    this.onSecond,
    this.small = false,
    this.primary = false,
    this.tells = false,
  });

  final AppGlyph icon;
  final String title;
  final String description;

  /// [description] says something the title does not (there is no connection, which holiday it is), so a phone shows
  /// it too. Without this a phone shows the title alone.
  final bool tells;

  /// In one of several cards of a page, where the sign and the words of a whole page would be too loud.
  final bool small;

  /// On a computer the action is the page's main one (the only thing to do in an empty studio) and not a way back.
  final bool primary;
  final String? actionLabel;

  /// Before the action's words, when it opens something with a sign of its own.
  final AppGlyph? actionIcon;
  final VoidCallback? onAction;

  /// On a computer, another way to begin beside [actionLabel], quieter than a [primary] one.
  final String? secondLabel;
  final VoidCallback? onSecond;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    return Padding(
      padding: EdgeInsets.all(small ? Space.lg : Space.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: small ? 48 : desk ? 64 : 72,
            height: small ? 48 : desk ? 64 : 72,
            decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
            child: AppGlyphIcon(icon, size: small ? 22 : desk ? 28 : 32, color: c.textBrand),
          ),
          const SizedBox(height: Space.md),
          Text(title, textAlign: TextAlign.center, style: (small ? AppText.labelLarge : desk || context.onPhone ? AppText.titleMedium : AppText.titleSmall).copyWith(color: desk ? c.textBrand : c.textPrimary)),
          if (context.onPhone ? tells : !desk || description.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: desk ? 360 : double.infinity),
              child: Text(
                description,
                textAlign: TextAlign.center,
                style: (context.onPhone ? context.under : small ? AppText.bodySmall : AppText.bodyMedium).copyWith(color: c.textSecondary),
              ),
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: Space.lg),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                AppButton(label: actionLabel!, icon: actionIcon, onPressed: onAction, size: AppButtonSize.small, style: desk && !primary ? AppButtonStyle.secondary : AppButtonStyle.primary),
                if (desk && secondLabel != null) AppButton(label: secondLabel!, onPressed: onSecond, size: AppButtonSize.small, style: AppButtonStyle.secondary),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Placeholder while content loads, in spilled ink: the shape filled with pale ink, a sliver of paint slipping out
/// from under it and drips under it growing as it breathes (2.4 s a breath). Every skeleton on screen breathes
/// together, because they all read the same wall clock. When the device asks for less motion nothing moves: the shape
/// only fades a little. In the look without ink it is a grey shape that pulses.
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

  /// How far the paint slips out from under the shape at the out-breath.
  static const drift = 3.0;

  /// How much of the brand ink the shape is filled with.
  static const tint = 0.14;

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
    // Navy at this strength reads as grey on a phone's white page, so the shapes there are pale azure.
    final (Color ink, double tint) = context.onPhone ? (c.bgAccentSubtle, widget.height > 60 && !widget.circle ? 0.45 : 0.8) : (c.textBrand, AppSkeleton.tint);
    if (!DisplayScope.of(context).components.hasInk) {
      return AnimatedBuilder(
        animation: _anim,
        builder: (_, _) => Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(c.bgSubtle, context.onPhone ? c.bgAccentSubtle : c.borderDefault, Curves.easeInOut.transform(1 - (2 * _anim.value - 1).abs())),
            shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.circle ? null : Radii.circular(widget.radius),
          ),
        ),
      );
    }
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, _) {
          // 0 at the out-breath (the paint slipped out, the drips run), 1 halfway through with all drawn back in.
          final held = Curves.easeInOut.transform(1 - (2 * _anim.value - 1).abs());
          return CustomPaint(
            // With no width given the shape fills what its parent offers, also where the parent does not stretch it.
            size: Size.infinite,
            painter: InkSkeletonPainter(
              circle: widget.circle,
              radius: widget.radius,
              ink: ink.withValues(alpha: reduced ? tint * (0.7 + 0.3 * held) : tint),
              splash: AppGlyphIcon.splashFor(c.textBrand).withValues(alpha: 0.75),
              slip: reduced ? 0 : AppSkeleton.drift * (1 - held),
              grown: reduced ? 0.4 : 1 - held,
            ),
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
    final card = context.onCard;
    return SizedBox(
      height: card ? 60 : 72,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: FlushRows.of(context) ? 0 : card ? DeskSizes.edge : Space.lg),
        child: const Row(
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

/// While a dialog's list of choices loads, the shape of its rows: the mark at the start and two lines of words.
class ChoiceRowsSkeleton extends StatelessWidget {
  const ChoiceRowsSkeleton({super.key, this.rows = 3});

  final int rows;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < rows; i++)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Row(
            spacing: 14,
            children: [
              AppSkeleton.circle(size: 22),
              Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 6, children: [AppSkeleton.line(width: 160), AppSkeleton(width: 110, height: 11)]),
            ],
          ),
        ),
    ],
  );
}

/// [onPrimary] draws on a primary-colored surface, such as a staff message bubble. [warning] and [danger] are the meter
/// colours of a budget that is about to run out or has (the same as [UsageMeter]'s).
enum ProgressTone { primary, accent, neutral, onPrimary, warning, danger }

/// How far along something is, as ink running down a track: wet at its head, dripping where it has passed. In the look
/// without ink it is a plain bar.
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
    final track = tone == ProgressTone.onPrimary ? c.textOnPrimary.withValues(alpha: 0.25) : c.borderDefault;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (!DisplayScope.of(context).components.hasInk) {
      return ClipRRect(
        borderRadius: Radii.circular(h / 2),
        child: SizedBox(
          height: h,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: track)),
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
    // The drips hang below the bar's own height, over whatever is under it.
    return SizedBox(
      width: double.infinity,
      height: h,
      // Red ink never drips, so a bar in the danger colour stays as it is.
      child: inkFlows(context) && tone != ProgressTone.danger
          ? InkLiveBar(value: value, color: color, track: track, rtl: rtl)
          : CustomPaint(painter: InkBarPainter(value: value, color: color, track: track, rtl: rtl)),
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

/// The width of the [InkSquiggle] a spinner draws and its ink width, and the same of the ring it is without ink.
enum SpinnerSize {
  small(32, 2.2, ring: 24, ringStroke: 3),
  medium(48, 2.8, ring: 40, ringStroke: 4),
  large(64, 3.4, ring: 56, ringStroke: 5);

  const SpinnerSize(this.dimension, this.stroke, {required this.ring, required this.ringStroke});
  final double dimension;
  final double stroke;
  final double ring;
  final double ringStroke;
}

/// Waiting for something: the hand-drawn squiggle in place of a spinning ring, everywhere in the app. In the look
/// without ink it is the ring.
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
    if (!DisplayScope.of(context).components.hasInk) {
      return SizedBox.square(
        dimension: size.ring,
        child: CircularProgressIndicator(strokeWidth: size.ringStroke, color: color, backgroundColor: c.borderDefault, semanticsLabel: 'טוען'),
      );
    }
    return Semantics(
      label: 'טוען',
      child: InkSquiggle(
        width: size.dimension,
        strokeWidth: size.stroke,
        color: color,
        plateColor: tone == ProgressTone.primary ? null : color.withValues(alpha: 0.3),
      ),
    );
  }
}
