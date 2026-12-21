import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'brand/ink_curtain.dart';
import 'motion/ink_island.dart';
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

/// Phone navigation: an island of ink floating over the page, with paint showing from under it and a drip hanging
/// from its lower edge. The chosen item stands on a light blot, the one shared indicator, which can be scrubbed across
/// the items (see [ScrubbableNavWrapper]).
///
/// It has no bar behind it: the page runs under it and shows around it, fading into the page's colour toward the
/// bottom edge. Put it in a `Scaffold` with `extendBody: true`; the page then finds the room the island takes in
/// `MediaQuery.paddingOf(context).bottom`, and the end of a list keeps that much free.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.index, required this.onChanged});

  final List<AppNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  static const double islandHeight = 66;

  /// The page shows this much beside the island, and at least this much under it.
  static const double margin = 12;

  /// The blot under the chosen item.
  static const Size blot = Size(72, 54);

  /// What stands on the island's ink, in both themes: the island is navy in both.
  static const Color onInk = Palette.white;
  static const Color onInkQuiet = Palette.navy200;
  static const Color blotColor = Palette.navy100;
  static const Color onBlot = Palette.navy900;

  /// The room under the island: above the phone's home indicator, without leaving a band of its full height.
  static double gapBelow(BuildContext context) => (MediaQuery.viewPaddingOf(context).bottom * 0.5 + Space.sm).clamp(margin, 28.0);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final curtain = inkCurtainColors(context);
    final ink = curtain.ink;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The page fades into its own colour behind the island, so a row passing under it does not fight the labels.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          top: -28,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.bgCanvas.withValues(alpha: 0), c.bgCanvas.withValues(alpha: 0.9)],
                  stops: const [0, 0.7],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(margin, Space.sm, margin, gapBelow(context)),
          child: SizedBox(
            height: islandHeight,
            child: CustomPaint(
              painter: InkIslandPainter(ink: ink, splash: curtain.splash, dripAt: 0.21, floats: true),
              child: ScrubbableNavWrapper(
                itemCount: items.length,
                selectedIndex: index,
                onSelected: onChanged,
                indicatorWidth: blot.width,
                indicatorHeight: blot.height,
                padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                // A painter has no size of its own: it takes the indicator's.
                indicator: const CustomPaint(size: Size.infinite, painter: InkBlotPainter(color: blotColor)),
                builder: (context, current) => Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: Pressable(
                          onTap: () => onChanged(i),
                          borderRadius: Radii.xl,
                          semanticLabel: items[i].label,
                          motion: PressMotion.none,
                          builder: (_, _) => _NavButton(item: items[i], index: i, current: current, ink: ink),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.index, required this.current, required this.ink});

  final AppNavItem item;
  final int index;
  final int current;
  final Color ink;

  bool get selected => index == current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // The ring around a badge is the colour it stands on, so it reads as cut out of it.
    final ground = selected ? AppBottomNav.blotColor : ink;
    return SizedBox(
      height: AppBottomNav.islandHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 56,
                height: 26,
                child: Center(
                  child: InkNavGlyph(
                    glyph: item.icon,
                    index: index,
                    selectedIndex: current,
                    color: selected ? AppBottomNav.onBlot : AppBottomNav.onInk,
                  ),
                ),
              ),
              if (item.count != null)
                PositionedDirectional(
                  top: -5,
                  end: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: ground, borderRadius: Radii.circular(Radii.full)),
                    child: CountBadge(item.count!),
                  ),
                )
              else if (item.dot)
                PositionedDirectional(
                  top: 0,
                  end: 10,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: c.actionDanger,
                      shape: BoxShape.circle,
                      border: Border.all(color: ground, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            maxLines: 1,
            style: AppText.labelSmall.copyWith(color: selected ? AppBottomNav.onBlot : AppBottomNav.onInkQuiet),
          ),
        ],
      ),
    );
  }
}
