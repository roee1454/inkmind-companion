import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
import 'app_phone.dart';
import 'motion/ink_focus.dart';
import 'motion/ink_soft.dart' show inkFlows;

/// Label above, bordered box, helper or error below. Shared by every input.
class FieldFrame extends StatelessWidget {
  const FieldFrame({
    super.key,
    this.label,
    this.helper,
    this.error,
    this.enabled = true,
    this.focused = false,
    required this.child,
    this.height = Sizes.controlMd,
    this.radius = Radii.md,
    this.fill,
    this.padding = const EdgeInsets.symmetric(horizontal: Space.lg),
  });

  final String? label;
  final String? helper;
  final String? error;
  final bool enabled;
  final bool focused;
  final Widget child;

  /// Null lets the box grow with its content (textarea).
  final double? height;
  final double radius;
  final Color? fill;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final height = desk && this.height == Sizes.controlMd ? 46.0 : this.height;
    final radius = desk && this.radius == Radii.md ? Radii.inner : this.radius;
    final resting = desk ? c.borderDefault : c.borderStrong;
    final hasError = error != null && enabled;
    final borderColor = !enabled
        ? c.borderDefault
        : hasError
        ? c.borderDanger
        : focused
        ? c.borderFocus
        : resting;
    final borderWidth = (focused && enabled) ? Strokes.thick : Strokes.thin;
    // A phone says what is wrong, and leaves out what only explains the field.
    final below = error ?? (context.onPhone ? null : helper);
    // Where the ink moves it writes the focused border itself, over the resting one.
    final written = inkFlows(context);
    final box = Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: fill ?? (enabled ? c.bgSurface : c.bgSubtle),
        borderRadius: Radii.circular(radius),
        border: Border.all(color: written && focused && enabled && !hasError ? resting : borderColor, width: written ? Strokes.thin : borderWidth),
      ),
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: Text(
              label!,
              style: AppText.labelMedium.copyWith(
                color: enabled ? c.textSecondary : c.textDisabled,
              ),
            ),
          ),
        if (written)
          InkFocusRing(
            focused: focused && enabled,
            color: hasError ? c.borderDanger : c.borderFocus,
            drips: !hasError,
            radius: radius,
            width: Strokes.thick,
            child: box,
          )
        else
          box,
        if (below != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(
              below,
              style: AppText.caption.copyWith(
                color: !enabled
                    ? c.textDisabled
                    : hasError
                    ? c.textDanger
                    : c.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

/// The frame draws the border, so the stock field must draw none (the theme's
/// inputDecorationTheme would otherwise add one inside it).
InputDecoration bareInputDecoration(String? hint, Color hintColor, TextStyle style) => InputDecoration(
  hintText: hint,
  hintStyle: style.copyWith(color: hintColor),
  isCollapsed: true,
  filled: false,
  contentPadding: EdgeInsets.zero,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  disabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  errorBorder: InputBorder.none,
  focusedErrorBorder: InputBorder.none,
);
