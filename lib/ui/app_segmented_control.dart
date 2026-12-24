import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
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
    this.shrink = false,
  });

  final List<String> options;

  /// How wide the options are against each other, when one has a longer name than the rest. Null: all as wide.
  final List<int>? flex;

  /// As wide as its longest option asks for, for a control beside other things in a row. Otherwise it fills its place.
  final bool shrink;

  /// The width one option asks for.
  static double optionWidth(BuildContext context, Iterable<String> options) {
    var widest = 0.0;
    for (final o in options) {
      final text = TextPainter(
        text: TextSpan(text: o, style: AppText.labelMedium),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (text.width > widest) widest = text.width;
      text.dispose();
    }
    return widest + Space.lg * 2;
  }

  /// -1 when none of them is chosen.
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // In the computer's card look: a pill, and the chosen option is filled.
    final desk = context.onDesk;
    final height = desk ? 40.0 : 44.0;
    return Container(
      height: height,
      width: shrink ? optionWidth(context, options) * options.length + Space.xs * 2 : null,
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: Radii.circular(desk ? height / 2 : Radii.md),
      ),
      child: ScrubbableNavWrapper(
        itemCount: options.length,
        selectedIndex: selectedIndex,
        onSelected: onChanged,
        flex: flex == null ? null : [for (final f in flex!) f.toDouble()],
        padding: const EdgeInsets.all(Space.xs),
        indicatorHeight: height - Space.xs * 2,
        indicatorTop: 0,
        indicator: DecoratedBox(
          decoration: BoxDecoration(color: desk ? c.actionPrimary : c.bgSurface, borderRadius: Radii.circular(desk ? height / 2 - Space.xs : Radii.sm)),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.labelMedium.copyWith(
                        color: i != current ? c.textSecondary : desk ? c.textOnPrimary : c.textPrimary,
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
