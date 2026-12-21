import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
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

/// Phone navigation: icon in an indicator pill with a label under it. The pill is one shared indicator that can be
/// scrubbed across the items (see [ScrubbableNavWrapper]).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.index, required this.onChanged});

  final List<AppNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(top: BorderSide(color: c.borderDefault)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A1F4D).withValues(alpha: 0.06),
            offset: const Offset(0, -2),
            blurRadius: 12,
          ),
        ],
      ),
      // The nav background runs to the very bottom edge. Below the labels it keeps only half of the phone's
      // home-indicator inset (at least Space.xs), so there is no empty band under the nav.
      child: Padding(
        padding: EdgeInsets.only(bottom: (MediaQuery.viewPaddingOf(context).bottom * 0.5).clamp(Space.xs, 24.0)),
        child: ScrubbableNavWrapper(
          itemCount: items.length,
          selectedIndex: index,
          onSelected: onChanged,
          indicatorWidth: 64,
          indicatorHeight: 32,
          indicatorTop: Space.md,
          indicator: DecoratedBox(
            decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.full)),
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
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // The pill behind the icon is the bar's shared indicator.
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
