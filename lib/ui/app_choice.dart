import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_controls.dart';
import 'app_icons.dart';
import 'app_menu.dart';
import 'app_segmented_control.dart';
import 'app_text_field.dart';
import 'pressable.dart';

/// A choice is drawn as chips only on a phone. On a computer ([AppMotion.isWide]) chips are not used anywhere: a single
/// choice is a segmented control or a dropdown, several choices are checkboxes, an action is a button.
bool _desktop(BuildContext context) => AppMotion.isWide(context);

/// One choice among a few options, by label: `[('שעה', 60), ('שעתיים', 120)]`.
///
/// Phone: a row of chips. Computer: a segmented control when there are two to five short options and one is chosen,
/// otherwise a dropdown field.
class AppChoice<T> extends StatelessWidget {
  const AppChoice({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.noneLabel,
    this.hint = 'בחרו אפשרות',
  });

  final List<(String, T)> options;
  final T? value;

  /// Null disables the choice. Called with null only when [noneLabel] is set and the choice is cleared.
  final ValueChanged<T?>? onChanged;

  /// When set, nothing may be chosen: on a phone tapping the chosen chip clears it; on a computer the dropdown has this
  /// entry first ("הכל", "ללא").
  final String? noneLabel;

  /// The dropdown's text while nothing is chosen.
  final String hint;

  static const int _maxSegments = 5;
  static const int _maxSegmentLabel = 12;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    if (!_desktop(context)) {
      return Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final o in options)
            AppChip(
              label: o.$1,
              selected: o.$2 == value,
              onSelected: onChanged == null ? null : (_) => onChanged(o.$2 == value && noneLabel != null ? null : o.$2),
            ),
        ],
      );
    }
    final index = options.indexWhere((o) => o.$2 == value);
    final segmented = noneLabel == null &&
        index >= 0 &&
        onChanged != null &&
        options.length >= 2 &&
        options.length <= _maxSegments &&
        options.every((o) => o.$1.length <= _maxSegmentLabel);
    if (segmented) {
      return AppSegmentedControl(options: [for (final o in options) o.$1], selectedIndex: index, onChanged: (i) => onChanged(options[i].$2));
    }
    return AppDropdown<T>(options: options, value: value, onChanged: onChanged, noneLabel: noneLabel, hint: hint);
  }
}

/// A dropdown field: the chosen label and a chevron, opening the options as a menu under it. The computer's way to pick
/// one of many; also used on a phone where a menu fits better than a sheet.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.noneLabel,
    this.hint = 'בחרו אפשרות',
    this.label,
    this.errorText,
  });

  final List<(String, T)> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String? noneLabel;
  final String hint;

  /// A label above the field, as on the other form fields.
  final String? label;

  /// What is wrong with the choice, under the field.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    String? shown;
    for (final o in options) {
      if (o.$2 == value) shown = o.$1;
    }
    shown ??= value == null ? noneLabel : null;
    return AppMenuButton(
      entries: [
        if (noneLabel != null)
          AppMenuEntry(label: noneLabel!, icon: value == null ? AppIcons.check : null, onSelected: () => onChanged?.call(null)),
        for (final o in options)
          AppMenuEntry(label: o.$1, icon: o.$2 == value ? AppIcons.check : null, onSelected: () => onChanged?.call(o.$2)),
      ],
      builder: (context, toggle) => AppSelectField(label: label, hint: hint, errorText: errorText, value: shown, enabled: onChanged != null, onTap: toggle),
    );
  }
}

/// Several choices among a few options.
///
/// Phone: chips that toggle. Computer: checkboxes with their labels, side by side where they fit.
class AppMultiChoice<T> extends StatelessWidget {
  const AppMultiChoice({super.key, required this.options, required this.selected, required this.onChanged, this.enabled});

  final List<(String, T)> options;
  final Set<T> selected;

  /// Called with the option and whether it is now chosen. Null disables every option.
  final void Function(T value, bool on)? onChanged;

  /// Whether one option may be changed; null allows all.
  final bool Function(T value)? enabled;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    bool can(T v) => onChanged != null && (enabled?.call(v) ?? true);
    if (!_desktop(context)) {
      return Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final o in options)
            AppChip(label: o.$1, selected: selected.contains(o.$2), onSelected: can(o.$2) ? (on) => onChanged!(o.$2, on) : null),
        ],
      );
    }
    return Wrap(
      spacing: Space.xl,
      runSpacing: Space.md,
      children: [
        for (final o in options)
          AppCheckbox(
            label: o.$1,
            value: selected.contains(o.$2),
            onChanged: can(o.$2) ? (on) => onChanged!(o.$2, on) : null,
          ),
      ],
    );
  }
}

/// Actions that put something in place, such as a placeholder into a message: chips on a phone, small buttons on a computer.
class AppActionChoices extends StatelessWidget {
  const AppActionChoices({super.key, required this.actions});

  final List<(String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.sm,
    runSpacing: Space.sm,
    children: [
      for (final a in actions)
        _desktop(context)
            ? AppButton(label: a.$1, icon: AppIcons.plus, style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: a.$2)
            : AppChip(label: a.$1, onSelected: (_) => a.$2()),
    ],
  );
}

/// One option that is on or off beside a list of others (a "different time" after the suggested ones): a chip on a phone,
/// a radio row on a computer.
class AppOptionToggle extends StatelessWidget {
  const AppOptionToggle({super.key, required this.label, required this.selected, required this.onChanged});

  final String label;
  final bool selected;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    if (!_desktop(context)) return AppChip(label: label, selected: selected, onSelected: onChanged);
    final c = context.colors;
    return Pressable(
      onTap: onChanged == null ? null : () => onChanged(!selected),
      borderRadius: Radii.md,
      semanticLabel: label,
      builder: (_, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppRadio(selected: selected),
            const SizedBox(width: Space.md),
            Text(label, style: AppText.bodyMedium.copyWith(color: onChanged == null ? c.textDisabled : c.textPrimary)),
          ],
        ),
      ),
    );
  }
}
