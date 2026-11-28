import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Two to four mutually exclusive views (list / week / month).
class AppSegmentedControl extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 44,
      padding: const EdgeInsets.all(Space.xs),
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: Radii.circular(Radii.md),
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: Pressable(
                onTap: () => onChanged(i),
                borderRadius: Radii.sm,
                semanticLabel: options[i],
                builder: (_, _) => AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selectedIndex ? c.bgSurface : Colors.transparent,
                    borderRadius: Radii.circular(Radii.sm),
                  ),
                  child: Text(
                    options[i],
                    style: AppText.labelMedium.copyWith(
                      color: i == selectedIndex ? c.textPrimary : c.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
