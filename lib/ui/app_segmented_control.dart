import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
import 'app_phone.dart';
import 'motion/ink_squiggle.dart';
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
    this.fit = false,
    this.marks,
    this.busy = false,
  });

  final List<String> options;

  /// How wide the options are against each other, when one has a longer name than the rest. Null: all as wide.
  final List<int>? flex;

  /// As wide as its longest option asks for, for a control beside other things in a row. Otherwise it fills its place.
  final bool shrink;

  /// Each option is as wide as its own words ask for, instead of all of them alike.
  final bool fit;

  /// A ring in a colour of its own before an option (an artist's), null for an option without one. The options are then as
  /// wide as what they hold ([fit]).
  final List<Color?>? marks;

  /// The chosen option is being saved: it shows so, and none of them takes a press.
  final bool busy;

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
    final desk = context.onDesk || context.onPhone;
    final height = context.onDesk ? 40.0 : 44.0;
    final marks = this.marks;
    final widths = marks == null && !fit ? null : [for (var i = 0; i < options.length; i++) optionWidth(context, [options[i]]) + (marks?[i] == null ? 0 : 20)];
    final flex = widths == null ? this.flex : [for (final w in widths) w.ceil()];
    return Container(
      height: height,
      width: !shrink
          ? null
          : (widths?.fold<double>(0, (sum, w) => sum + w.ceil()) ?? optionWidth(context, options) * options.length) + Space.xs * 2,
      decoration: BoxDecoration(
        color: context.onPhone ? c.bgSurface : c.bgSubtle,
        border: context.onPhone ? Border.all(color: c.borderDefault) : null,
        borderRadius: Radii.circular(desk ? height / 2 : Radii.md),
      ),
      child: ScrubbableNavWrapper(
        itemCount: options.length,
        selectedIndex: selectedIndex,
        onSelected: busy ? (_) {} : onChanged,
        flex: flex == null ? null : [for (final f in flex) f.toDouble()],
        padding: const EdgeInsets.all(Space.xs),
        // The ring round it on a phone takes its line from the inside.
        indicatorHeight: height - Space.xs * 2 - (context.onPhone ? Strokes.thin * 2 : 0),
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
                  onTap: busy ? null : () => onChanged(i),
                  borderRadius: Radii.sm,
                  semanticLabel: options[i],
                  motion: PressMotion.none,
                  builder: (_, _) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (marks?[i] != null) ...[
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(color: c.bgSurface, shape: BoxShape.circle, border: Border.all(color: marks![i]!, width: 2)),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (busy && i == selectedIndex) ...[
                        InkSquiggle(width: 20, strokeWidth: 2, color: desk ? c.textOnPrimary : c.textBrand, plateColor: (desk ? c.textOnPrimary : c.textBrand).withValues(alpha: 0.3)),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          options[i],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.labelMedium.copyWith(
                            color: i != current ? (busy ? c.textDisabled : c.textSecondary) : desk ? c.textOnPrimary : c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
