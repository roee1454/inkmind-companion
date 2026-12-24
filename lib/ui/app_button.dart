import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
import 'brand/ink_curtain.dart';
import 'motion/ink_check.dart';
import 'motion/ink_island.dart';
import 'motion/ink_soft.dart';
import 'motion/ink_squiggle.dart';

/// [dangerSubtle] opens a destructive question from among other actions; [danger] answers it.
enum AppButtonStyle { primary, secondary, tertiary, inverse, danger, dangerSubtle }

enum AppButtonSize { medium, small }

/// Button from the design system. `onPressed: null` renders the disabled look.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.loading = false,
    this.done = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final AppButtonSize size;
  final AppGlyph? icon;
  final bool loading;

  /// The action finished: the check writes itself in ink before the label ([InkCheck]). For actions that matter, shown
  /// for a moment before the screen moves on.
  final bool done;

  /// Fill the available width (sheet and dialog footers).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null && !loading;
    final medium = size == AppButtonSize.medium;
    final textStyle = medium ? AppText.labelLarge : AppText.labelMedium;
    // In the computer's card look a button is a pill, a little lower, and only the first one of a page is filled.
    final desk = context.onDesk;
    final height = desk ? (medium ? 44.0 : 36.0) : (medium ? Sizes.controlMd : Sizes.controlSm);

    return Pressable(
      onTap: enabled ? onPressed : null,
      borderRadius: desk ? height / 2 : Radii.md,
      semanticLabel: label,
      builder: (context, pressed) {
        // A filled button is soft where the ink moves: the dent under the finger shows the press, not a colour.
        final outlined = desk && style == AppButtonStyle.secondary;
        final soft = style != AppButtonStyle.tertiary && inkFlows(context);
        var (Color bg, Color fg) = _colors(c, pressed && !soft, enabled);
        if (outlined) (bg, fg) = (pressed && !soft ? c.bgSubtle : c.bgSurface, enabled ? c.textBrand : c.textDisabled);
        if (desk && style == AppButtonStyle.tertiary && enabled) fg = c.textLink;
        final border = outlined || style == AppButtonStyle.inverse
            ? Border.all(color: c.borderDefault, width: Strokes.thin)
            : null;
        return InkSoft(
          color: bg,
          border: border,
          radius: desk ? height / 2 : Radii.md,
          enabled: enabled && soft,
          drips: style == AppButtonStyle.primary || (style == AppButtonStyle.secondary && !desk),
          child: Container(
            height: height,
            constraints: BoxConstraints(minWidth: expand ? double.infinity : 0),
            padding: EdgeInsets.symmetric(horizontal: medium ? (desk ? 20 : Space.xl) : (desk ? 14 : Space.lg)),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Loading keeps the label and puts the spinner before it, on the disabled look (as designed).
                if (loading) ...[
                  InkSquiggle(width: 26, strokeWidth: 2, color: c.textLink, plateColor: c.textLink.withValues(alpha: 0.3)),
                  const SizedBox(width: Space.sm),
                ] else if (done) ...[
                  InkCheck(size: Sizes.iconMd, color: fg),
                  const SizedBox(width: Space.sm),
                ] else if (icon != null) ...[
                  AppGlyphIcon(icon!, size: desk ? 20 : Sizes.iconMd, color: fg),
                  const SizedBox(width: Space.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  (Color, Color) _colors(AppColors c, bool pressed, bool enabled) {
    if (!enabled) {
      return switch (style) {
        AppButtonStyle.tertiary => (Colors.transparent, c.textDisabled),
        AppButtonStyle.inverse => (c.actionInverse, c.textDisabled),
        _ => (c.actionPrimaryDisabled, c.textDisabled),
      };
    }
    return switch (style) {
      AppButtonStyle.primary => (
        pressed ? c.actionPrimaryPressed : c.actionPrimary,
        c.textOnPrimary,
      ),
      AppButtonStyle.secondary => (
        pressed ? c.actionSecondaryPressed : c.actionSecondary,
        c.textOnSecondary,
      ),
      AppButtonStyle.tertiary => (
        pressed ? c.actionTertiaryPressed : Colors.transparent,
        c.textBrand,
      ),
      AppButtonStyle.inverse => (
        pressed ? c.actionInversePressed : c.actionInverse,
        c.textOnInverse,
      ),
      AppButtonStyle.danger => (
        pressed ? c.actionDangerPressed : c.actionDanger,
        c.textOnDanger,
      ),
      AppButtonStyle.dangerSubtle => (c.bgDangerSubtle, c.textDanger),
    };
  }
}

/// Square icon-only button (toolbar actions).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.badge = false,
    this.quiet = false,
  });

  final AppGlyph icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final bool badge;

  /// Repeated on every row of a list: the sign steps back until the mouse is on its row.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // With a mouse the label shows on hover; touch is left alone (no long-press tip), and screen readers already hear it.
    return Tooltip(
      message: semanticLabel,
      triggerMode: TooltipTriggerMode.manual,
      excludeFromSemantics: true,
      waitDuration: const Duration(milliseconds: 500),
      child: Pressable(
        onTap: onPressed,
        borderRadius: Radii.full,
        semanticLabel: semanticLabel,
        builder: (context, pressed) => Container(
          width: Sizes.controlSm,
          height: Sizes.controlSm,
          decoration: BoxDecoration(
            color: pressed ? c.actionTertiaryPressed : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AppGlyphIcon(
                icon,
                color: onPressed == null
                    ? c.iconDisabled
                    : quiet
                    ? c.textTertiary
                    : c.iconPrimary,
                tintOpacity: quiet ? 0.35 : 1,
              ),
              if (badge)
                PositionedDirectional(
                  top: 8,
                  end: 9,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: c.actionDanger,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.bgSurface, width: 2),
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

/// The way back from a page one level down: a small island of ink with paint showing from under it, the size of an
/// [AppIconButton]. In the look without ink, and in the computer's card look, it is an [AppIconButton]. Every page with a way back uses this one.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  static const String label = 'חזרה';

  @override
  Widget build(BuildContext context) {
    if (context.onDesk || !DisplayScope.of(context).components.hasInk) return AppIconButton(icon: AppIcons.back, onPressed: onPressed, semanticLabel: label);
    final curtain = inkCurtainColors(context);
    // With a mouse the label shows on hover; touch is left alone (no long-press tip), and screen readers already hear it.
    return Tooltip(
      message: label,
      triggerMode: TooltipTriggerMode.manual,
      excludeFromSemantics: true,
      waitDuration: const Duration(milliseconds: 500),
      child: Pressable(
        onTap: onPressed,
        borderRadius: Radii.lg,
        semanticLabel: label,
        builder: (context, pressed) => SizedBox.square(
          dimension: Sizes.controlSm,
          child: CustomPaint(
            painter: InkIslandPainter(ink: curtain.ink, splash: curtain.splash, radius: 17, rough: 0.9, step: 7, seed: 2, splashOffset: const Offset(2, 2.5)),
            child: Center(child: AppGlyphIcon(AppIcons.back, size: 20, color: curtain.logo)),
          ),
        ),
      ),
    );
  }
}
