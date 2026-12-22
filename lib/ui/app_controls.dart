import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_icons.dart';
import 'motion/ink_soft.dart' show inkFlows;
import 'motion/ink_toggles.dart';
import 'pressable.dart';
import 'app_glyph.dart';

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.value, required this.onChanged, this.label});

  final bool value;

  /// Null disables the checkbox.
  final ValueChanged<bool>? onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onChanged != null;
    return Pressable(
      onTap: enabled ? () => onChanged!(!value) : null,
      borderRadius: Radii.xs,
      semanticLabel: label,
      builder: (_, _) {
        final Color fill = !enabled
            ? (value ? c.actionPrimaryDisabled : c.bgSubtle)
            : (value ? c.actionPrimary : c.bgSurface);
        final Color? border = value
            ? null
            : (enabled ? c.borderStrong : c.borderDefault);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (inkFlows(context))
              InkCheckMark(value: value, enabled: enabled, tick: AppIcons.check)
            else
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: Radii.circular(Radii.xs),
                  border: border == null ? null : Border.all(color: border, width: Strokes.thick),
                ),
                child: value
                    ? AppGlyphIcon(AppIcons.check, size: 18, color: enabled ? c.textOnPrimary : c.textDisabled)
                    : null,
              ),
            if (label != null) ...[
              const SizedBox(width: Space.md),
              Flexible(
                child: Text(
                  label!,
                  style: AppText.bodyMedium.copyWith(
                    color: enabled ? c.textPrimary : c.textDisabled,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// A round single-choice mark. It only draws; the row around it owns the tap and the selection.
class AppRadio extends StatelessWidget {
  const AppRadio({super.key, required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (inkFlows(context)) return InkRadioMark(selected: selected);
    final c = context.colors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.bgSurface,
        border: Border.all(color: selected ? c.actionPrimary : c.borderStrong, width: Strokes.thick),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: selected ? 12 : 0,
        height: selected ? 12 : 0,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c.actionPrimary),
      ),
    );
  }
}

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged, this.semanticLabel});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onChanged != null;
    final Color track = value
        ? (enabled ? c.actionPrimary : c.actionPrimaryDisabled)
        : c.bgSubtle;
    final Color thumb = value
        ? (enabled ? c.textOnPrimary : c.bgSurface)
        : (enabled ? c.iconSecondary : c.iconDisabled);
    return Pressable(
      onTap: enabled ? () => onChanged!(!value) : null,
      borderRadius: Radii.full,
      semanticLabel: semanticLabel,
      builder: (_, _) => inkFlows(context) ? InkSwitchMark(value: value, enabled: enabled) : AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 52,
        height: 32,
        padding: const EdgeInsets.all(Space.xs),
        decoration: BoxDecoration(
          color: track,
          borderRadius: Radii.circular(Radii.full),
          border: value
              ? null
              : Border.all(
                  color: enabled ? c.borderStrong : c.borderDefault,
                  width: Strokes.thick,
                ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 160),
          alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: value ? 24 : 16,
            height: value ? 24 : 16,
            decoration: BoxDecoration(color: thumb, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

/// Selectable pill (filters, service types).
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, this.selected = false, this.onSelected});

  final String label;
  final bool selected;

  /// Null disables the chip.
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onSelected != null;
    return Pressable(
      onTap: enabled ? () => onSelected!(!selected) : null,
      borderRadius: Radii.full,
      semanticLabel: label,
      builder: (_, pressed) {
        final Color bg = !enabled
            ? c.bgSubtle
            : selected
            ? c.bgAccentSubtle
            : (pressed ? c.bgSubtle : c.bgSurface);
        final Color border = !enabled
            ? c.borderDefault
            : selected
            ? c.borderFocus
            : c.borderStrong;
        final Color fg = !enabled
            ? c.textDisabled
            : selected
            ? c.textBrand
            : c.textPrimary;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: Sizes.controlSm,
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: Radii.circular(Radii.full),
            border: Border.all(color: border, width: selected ? Strokes.thick : Strokes.thin),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                AppGlyphIcon(AppIcons.check, size: 18, color: fg),
                const SizedBox(width: Space.xs),
              ],
              Text(label, style: AppText.labelMedium.copyWith(color: fg)),
            ],
          ),
        );
      },
    );
  }
}
