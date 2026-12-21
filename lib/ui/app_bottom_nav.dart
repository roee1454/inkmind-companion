import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'motion/ink_line.dart';
import 'motion/ink_nav_glyph.dart';
import 'motion/scrubbable_nav_wrapper.dart';
import 'app_glyph.dart';
import 'pressable.dart';

class AppNavItem {
  const AppNavItem({required this.icon, required this.label, this.count, this.dot = false});

  final AppGlyph icon;
  final String label;
  final int? count;
  final bool dot;
}

/// Phone navigation: icons with a label under each. The bar's upper edge is a line of ink ([InkLinePainter]) that
/// gathers and drips over the chosen item; the gathered ink is the one shared indicator, and can be scrubbed across
/// the items (see [ScrubbableNavWrapper]).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.index, required this.onChanged});

  final List<AppNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  /// How wide the ink gathers over the chosen item.
  static const double gatherWidth = 62;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = c.textBrand;
    final splash = AppGlyphIcon.splashFor(ink);
    return ColoredBox(
      color: c.bgSurface,
      // The nav background runs to the very bottom edge. Below the labels it keeps only half of the phone's
      // home-indicator inset (at least Space.xs), so there is no empty band under the nav.
      child: Padding(
        padding: EdgeInsets.only(bottom: (MediaQuery.viewPaddingOf(context).bottom * 0.5).clamp(Space.xs, 24.0)),
        child: ScrubbableNavWrapper(
          itemCount: items.length,
          selectedIndex: index,
          onSelected: onChanged,
          indicatorWidth: gatherWidth,
          indicatorHeight: InkLine.band,
          indicatorTop: 0,
          lift: false,
          trackBuilder: (context, centre, width, rest) => CustomPaint(
            painter: InkLinePainter(
              ink: ink,
              splash: splash,
              hangs: true,
              gather: (centre: centre, width: width, drip: InkLine.dripFor(width, rest)),
            ),
          ),
          builder: (context, current) => Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Pressable(
                    onTap: () => onChanged(i),
                    borderRadius: Radii.lg,
                    semanticLabel: items[i].label,
                    motion: PressMotion.none,
                    builder: (_, _) => _NavButton(item: items[i], index: i, current: current),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.index, required this.current});

  final AppNavItem item;
  final int index;
  final int current;

  bool get selected => index == current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.textBrand : c.iconSecondary;
    return Padding(
      // Room above the icon for the ink that gathers and drips over the chosen item.
      padding: const EdgeInsets.only(top: 20, bottom: Space.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 64,
                height: 32,
                child: Center(child: InkNavGlyph(glyph: item.icon, index: index, selectedIndex: current, color: color)),
              ),
              if (item.count != null)
                PositionedDirectional(top: -2, end: 8, child: CountBadge(item.count!))
              else if (item.dot)
                PositionedDirectional(
                  top: 2,
                  end: 14,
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
          const SizedBox(height: Space.xs),
          Text(
            item.label,
            style: AppText.labelSmall.copyWith(color: selected ? c.textBrand : c.textSecondary),
          ),
        ],
      ),
    );
  }
}
