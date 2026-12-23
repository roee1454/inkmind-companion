import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'brand/ink_landing.dart';
import 'motion/ink_island.dart';
import 'motion/ink_live.dart';
import 'motion/ink_nav_glyph.dart';
import 'motion/ink_wet_island.dart';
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

/// Phone navigation, white in both of its looks ([DisplayLook.navigation]): a plain bar along the foot of the screen, or
/// an island floating over the page whose lower edge is wet with ink. The chosen item stands on the one shared
/// indicator, which can be scrubbed across the items (see [ScrubbableNavWrapper]); how the ink answers a touch follows
/// the look of the shared components.
///
/// The page runs under it: put it in a `Scaffold` with `extendBody: true`. The page then finds the room it takes in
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

  /// The space between the island's ends and its items.
  static const double inset = Space.xs;

  /// The room under the island: above the phone's home indicator, without leaving a band of its full height.
  static double gapBelow(BuildContext context) => (MediaQuery.viewPaddingOf(context).bottom * 0.5 + Space.sm).clamp(margin, 28.0);

  /// The key of the one navigation of the app's frame, so ink that pours in from elsewhere finds it ([placeIn]).
  static final frameKey = GlobalKey(debugLabel: 'navigation');

  /// Where the navigation with this [key] (the app's own by default) is now, in [space]'s coordinates: its island (or
  /// the plain bar), and the middle of the chosen item. Null while a page without it is shown.
  static InkTarget? placeIn(RenderBox space, {GlobalKey? key}) {
    final at = key ?? frameKey;
    final context = at.currentContext, widget = at.currentWidget, box = context?.findRenderObject();
    if (context == null || !context.mounted || widget is! AppBottomNav || box is! RenderBox || !box.hasSize || !box.attached) return null;
    final whole = box.localToGlobal(Offset.zero, ancestor: space) & box.size;
    final n = widget.items.length;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final slot = rtl ? n - 1 - widget.index : widget.index;
    if (DisplayScope.of(context).navigation == NavLook.plain) {
      return (box: whole, mark: Offset(whole.left + whole.width * (slot + 0.5) / n, whole.top + Space.md + 16), island: false, vessel: null);
    }
    final island = Rect.fromLTWH(whole.left + margin, whole.top + Space.sm, whole.width - margin * 2, islandHeight);
    return (
      box: island,
      mark: Offset(island.left + inset + (island.width - inset * 2) * (slot + 0.5) / n, island.center.dy),
      island: true,
      vessel: null,
    );
  }

  @override
  Widget build(BuildContext context) => switch (DisplayScope.of(context).navigation) {
    NavLook.plain => _PlainBar(items: items, index: index, onChanged: onChanged),
    // The ink moves by itself: the page beside it is not painted again for that.
    NavLook.ink => RepaintBoundary(child: _InkIsland(items: items, index: index, onChanged: onChanged)),
  };
}

/// The bar without ink: the full width on the surface colour, a pill behind the chosen icon.
class _PlainBar extends StatelessWidget {
  const _PlainBar({required this.items, required this.index, required this.onChanged});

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
        boxShadow: const [BoxShadow(color: Color(0x0F0A1F4D), offset: Offset(0, -2), blurRadius: 12)],
      ),
      // The bar runs to the very bottom edge. Below the labels it keeps only half of the phone's home-indicator inset (at
      // least Space.xs), so there is no empty band under them.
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
          builder: (context, current) => _Items(
            items: items,
            onChanged: onChanged,
            radius: Radii.lg,
            builder: (i) => _PlainItem(item: items[i], selected: i == current),
          ),
        ),
      ),
    );
  }
}

/// The items sharing the width, each a button for the keyboard and screen readers.
class _Items extends StatelessWidget {
  const _Items({required this.items, required this.onChanged, required this.radius, required this.builder});

  final List<AppNavItem> items;
  final ValueChanged<int> onChanged;
  final double radius;
  final Widget Function(int index) builder;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < items.length; i++)
        Expanded(
          child: Pressable(
            onTap: () => onChanged(i),
            borderRadius: radius,
            semanticLabel: items[i].label,
            motion: PressMotion.none,
            builder: (_, _) => builder(i),
          ),
        ),
    ],
  );
}

class _PlainItem extends StatelessWidget {
  const _PlainItem({required this.item, required this.selected});

  final AppNavItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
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
                child: Center(child: AppGlyphIcon(item.icon, color: selected ? c.textBrand : c.iconSecondary)),
              ),
              if (item.count != null)
                PositionedDirectional(top: -2, end: 8, child: CountBadge(item.count!))
              else if (item.dot)
                PositionedDirectional(top: 2, end: 14, child: _Dot(ground: c.bgSurface)),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text(item.label, maxLines: 1, style: AppText.labelSmall.copyWith(color: selected ? c.textBrand : c.textSecondary)),
        ],
      ),
    );
  }
}

/// The white island that came up out of the ink ([InkWetIsland]), with a blot of ink under the chosen item.
class _InkIsland extends StatefulWidget {
  const _InkIsland({required this.items, required this.index, required this.onChanged});

  final List<AppNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  State<_InkIsland> createState() => _InkIslandState();
}

class _InkIslandState extends State<_InkIsland> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, (dt) => _island?.step(dt) ?? false);
  InkWetIsland? _island;

  @override
  void didUpdateWidget(_InkIsland old) {
    super.didUpdateWidget(old);
    final island = _island;
    if (old.index == widget.index || island == null || MediaQuery.disableAnimationsOf(context)) return;
    final look = DisplayScope.of(context).components;
    if (!look.flows) return;
    island.knock(from: _placeOf(old.index, island.size.width), to: _placeOf(widget.index, island.size.width), look: look);
    _clock.wake();
  }

  double _placeOf(int index, double width) {
    final n = widget.items.length;
    final slot = Directionality.of(context) == TextDirection.rtl ? n - 1 - index : index;
    return AppBottomNav.inset + (width - AppBottomNav.inset * 2) * (slot + 0.5) / n;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const blot = AppBottomNav.blot;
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
          padding: EdgeInsets.fromLTRB(AppBottomNav.margin, Space.sm, AppBottomNav.margin, AppBottomNav.gapBelow(context)),
          child: SizedBox(
            height: AppBottomNav.islandHeight,
            child: LayoutBuilder(
              builder: (context, box) {
                final size = Size(box.maxWidth, AppBottomNav.islandHeight);
                if (_island?.size != size) _island = InkWetIsland(size: size);
                return CustomPaint(
                  painter: InkWetIslandPainter(
                    _island!,
                    surface: c.bgSurface,
                    ink: c.textBrand,
                    splash: AppGlyphIcon.splashFor(c.textBrand),
                    repaint: _clock,
                  ),
                  child: ScrubbableNavWrapper(
                    itemCount: widget.items.length,
                    selectedIndex: widget.index,
                    onSelected: widget.onChanged,
                    indicatorWidth: blot.width,
                    indicatorHeight: blot.height,
                    padding: const EdgeInsets.symmetric(horizontal: AppBottomNav.inset),
                    // The ink that falls here falls off the island, not off the blot.
                    mark: InkMark(color: c.textBrand, radius: 22, dripWidth: 0),
                    // A painter has no size of its own: it takes the indicator's.
                    indicator: CustomPaint(size: Size.infinite, painter: InkBlotPainter(color: c.textBrand, fleck: false)),
                    builder: (context, current) => _Items(
                      items: widget.items,
                      onChanged: widget.onChanged,
                      radius: Radii.xl,
                      builder: (i) => _IslandItem(item: widget.items[i], index: i, current: current),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _IslandItem extends StatelessWidget {
  const _IslandItem({required this.item, required this.index, required this.current});

  final AppNavItem item;
  final int index;
  final int current;

  bool get selected => index == current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // The ring around a badge is the colour it stands on, so it reads as cut out of it.
    final ground = selected ? c.textBrand : c.bgSurface;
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
                    color: selected ? c.textOnPrimary : c.textBrand,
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
                PositionedDirectional(top: 0, end: 10, child: _Dot(ground: ground)),
            ],
          ),
          const SizedBox(height: 2),
          Text(item.label, maxLines: 1, style: AppText.labelSmall.copyWith(color: selected ? c.textOnPrimary : c.textSecondary)),
        ],
      ),
    );
  }
}

/// Something new, without a number: a dot with a ring in the colour it stands on.
class _Dot extends StatelessWidget {
  const _Dot({required this.ground});

  final Color ground;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color: context.colors.actionDanger,
      shape: BoxShape.circle,
      border: Border.all(color: ground, width: 2),
    ),
  );
}
