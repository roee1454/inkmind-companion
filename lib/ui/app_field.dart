import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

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
    final hasError = error != null && enabled;
    final borderColor = !enabled
        ? c.borderDefault
        : hasError
        ? c.borderDanger
        : focused
        ? c.borderFocus
        : c.borderStrong;
    final borderWidth = (focused && enabled) ? Strokes.thick : Strokes.thin;
    final below = error ?? helper;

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
        Container(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: fill ?? (enabled ? c.bgSurface : c.bgSubtle),
            borderRadius: Radii.circular(radius),
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: child,
        ),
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
