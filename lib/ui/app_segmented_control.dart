import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion/scrubbable_nav_wrapper.dart';
import 'pressable.dart';

/// Two to four mutually exclusive views (list / week / month). The selected background is one shared indicator that
/// can be scrubbed across the options (see [ScrubbableNavWrapper]).
class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    this.flex,
  });

  final List<String> options;

  /// How wide the options are against each other, when one has a longer name than the rest. Null: all as wide.
  final List<int>? flex;

  /// -1 when none of them is chosen.
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: Radii.circular(Radii.md),
      ),
      child: ScrubbableNavWrapper(
        itemCount: options.length,
        selectedIndex: selectedIndex,
        onSelected: onChanged,
        flex: flex == null ? null : [for (final f in flex!) f.toDouble()],
        padding: const EdgeInsets.all(Space.xs),
        indicatorHeight: 44 - Space.xs * 2,
        indicatorTop: 0,
        indicator: DecoratedBox(
          decoration: BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(Radii.sm)),
        ),
        builder: (context, current) => Row(
          children: [
            for (var i = 0; i < options.length; i++)
              Expanded(
                flex: flex?[i] ?? 1,
                child: Pressable(
                  onTap: () => onChanged(i),
                  borderRadius: Radii.sm,
                  semanticLabel: options[i],
                  motion: PressMotion.none,
                  builder: (_, _) => Center(
                    child: Text(
                      options[i],
                      style: AppText.labelMedium.copyWith(
                        color: i == current ? c.textPrimary : c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
