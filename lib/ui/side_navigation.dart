import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_avatar.dart';
import 'app_badge.dart';
import 'app_glyph.dart';
import 'brand/ink_landing.dart';
import 'brand/logo_mark.dart';
import 'motion/ink_column.dart';
import 'motion/ink_island.dart';
import 'motion/ink_live.dart';
import 'motion/ink_nav_glyph.dart';
import 'motion/ink_row_mark.dart';
import 'motion/ink_mesh.dart';
import 'motion/ink_soft.dart';
import 'motion/ink_wet_island.dart';
import 'motion/page_arrival.dart';
import 'pressable.dart';

class SideNavItemData {
  const SideNavItemData({required this.icon, required this.label, this.count});

  final AppGlyph icon;
  final String label;

  /// Unread or waiting items, shown as a badge at the end of the row; null shows none.
  final int? count;
}

/// Desktop side navigation: brand, items, profile at the bottom. The computer's form of `AppBottomNav`, and white like it
/// in both looks: a plain column at the window's edge, or an island beside the page whose lower edge is wet with ink,
/// where the chosen row stands on a blot.
///
/// In the looks that flow the blot runs from row to row, and the mouse pointer leaves a thin wash of ink on the row it is
/// over. The ink of the opening and of signing in ends here ([placeIn]).
class SideNavigation extends StatefulWidget {
  const SideNavigation({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.profileName,
    this.profileRole,
    this.profileInitials,
    this.profileImage,
  });

  /// The island with the page showing around it, and the plain column.
  static const double islandWidth = 264;
  static const double plainWidth = 240;

  /// The page shows this much around the island.
  static const double margin = 16;

  static double widthOf(BuildContext context) => DisplayScope.of(context).navigation == NavLook.ink ? islandWidth : plainWidth;

  /// The key of the one side navigation of the app's frame, so ink that comes from elsewhere finds it ([placeIn]).
  static final frameKey = GlobalKey<SideNavigationState>(debugLabel: 'side navigation');

  /// Where the island of the navigation with this [key] (the app's own by default) is now, in [space]'s coordinates. Null
  /// where there is none, and for the plain column, which holds no ink.
  static InkTarget? placeIn(RenderBox space, {GlobalKey<SideNavigationState>? key}) => (key ?? frameKey).currentState?._placeIn(space);

  final List<SideNavItemData> items;
  final int index;
  final ValueChanged<int> onChanged;
  final String? profileName;
  final String? profileRole;
  final String? profileInitials;
  final ImageProvider? profileImage;

  @override
  State<SideNavigation> createState() => SideNavigationState();
}

class SideNavigationState extends State<SideNavigation> with SingleTickerProviderStateMixin implements InkVessel {
  static const _markHeight = 32.0;
  static const _radius = 20.0;

  /// The space between the island's edge and what is in it; the profile stands clear of the wet edge.
  static const _padding = EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, Space.lg);

  late final _clock = InkClock(this, _step);
  final _space = GlobalKey();
  final _lockup = GlobalKey();

  InkWetIsland? _island;

  /// The blot of the chosen row, in the looks where it flows; in the others each row has its own.
  InkRowMark? _mark;
  InkColumn? _column;
  bool _held = false;
  double? _rising;

  /// Ink covers more than the chosen row: what is written there is painted once more over it, light.
  bool _covered = false;

  /// The rows scroll in a window too short for all of them.
  final _scroll = ScrollController();
  bool _scrolls = false;
  double _rowsHeight = 0;
  double get _scrolled => _scrolls && _scroll.hasClients ? _scroll.offset : 0;

  int? _over;
  final InkSpring _washAt = InkSpring(0, stiffness: 420, damping: 0.78);
  final InkSpring _washShown = InkSpring(0, stiffness: 300, damping: 1);

  static const _rowsTop = Space.md + Space.md * 2 + _markHeight + Space.sm;

  /// The chosen row's blot is there: ink that builds the island leaves it behind once it has run past the row.
  bool get _marked => _mark != null && (_column?.past(_mark!.at - _scrolled + Sizes.controlMd / 2 + 8) ?? true);

  /// The middle of a row, from the island's upper edge, as long as nothing is scrolled.
  static double _rowAt(int index) => _rowsTop + index * (Sizes.controlMd + Space.xs) + Sizes.controlMd / 2;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _setMark();
  }

  void _setMark() {
    final lively = DisplayScope.of(context).components == InkLook.lively;
    if (!inkFlows(context)) {
      _mark = null;
    } else if (_mark?.lively != lively) {
      const width = SideNavigation.islandWidth - SideNavigation.margin * 2;
      _mark = InkRowMark(size: Size(width - _padding.horizontal, Sizes.controlMd), radius: _radius, at: _rowAt(widget.index), lively: lively);
    }
  }

  @override
  void didUpdateWidget(SideNavigation old) {
    super.didUpdateWidget(old);
    final mark = _mark;
    if (old.index == widget.index || mark == null) return;
    if (_island == null || DisplayScope.of(context).navigation == NavLook.plain) return mark.jump(_rowAt(widget.index));
    _wash();
    mark.go(_rowAt(widget.index));
    _covered = true;
    _clock.wake();
  }

  @override
  void dispose() {
    _clock.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _step(double dt) {
    final island = _island;
    if (island == null) return false;
    final look = DisplayScope.of(context).components, mark = _mark, column = _column, width = island.size.width;
    mark?.step(dt, onArrive: () => island.knock(from: width * 0.75, to: width * 0.3, look: look));
    if (column != null && !column.step(dt, onFoot: () => island.soak(look: InkLook.lively))) _column = null;
    if (_rising case final since?) {
      _rising = since + dt;
      if (since < _soaksAt && since + dt >= _soaksAt) island.soak(look: InkLook.gentle);
      if (since > _riseFor) _rising = null;
    }
    _washAt.step(dt);
    _washShown.step(dt);
    final moving = island.step(dt), flowing = mark != null && !mark.still;
    final covered = _column != null || flowing;
    if (covered != _covered) setState(() => _covered = covered);
    return moving || covered || _rising != null || !_washAt.still || !_washShown.still;
  }

  // ---- the pointer

  void _hover(int index, bool over) {
    if (over) {
      if (_washShown.x < 0.05) _washAt.jump(_rowAt(index));
      _over = index;
    } else if (_over == index) {
      _over = null;
    }
    _wash();
    _clock.wake();
  }

  /// The chosen row has ink enough.
  void _wash() {
    final over = _over, shown = over != null && over != widget.index;
    if (shown) _washAt.to = _rowAt(over);
    _washShown.to = shown ? 1 : 0;
  }

  // ---- the ink of the opening and of signing in

  InkTarget? _placeIn(RenderBox space) {
    final box = _space.currentContext?.findRenderObject();
    if (!mounted || box is! RenderBox || !box.hasSize || !box.attached || DisplayScope.of(context).navigation == NavLook.plain) return null;
    final island = box.localToGlobal(Offset.zero, ancestor: space) & box.size;
    return (box: island, mark: Offset(island.center.dx, island.top + _rowAt(widget.index) - _scrolled), island: true, vessel: this);
  }

  @override
  Rect logoIn(RenderBox space) {
    final box = _lockup.currentContext!.findRenderObject()! as RenderBox, size = LogoMark.sizeFor(_markHeight);
    final whole = box.localToGlobal(Offset.zero, ancestor: space) & box.size;
    final left = Directionality.of(context) == TextDirection.rtl ? whole.right - size.width : whole.left;
    return Rect.fromLTWH(left, whole.center.dy - size.height / 2, size.width, size.height);
  }

  /// When the ink that comes up with the island reaches its edge, and when it stands in its place.
  static const _soaksAt = 0.3;
  static const _riseFor = 0.7;

  void _start(VoidCallback change) {
    if (!mounted) return;
    setState(change);
    _clock.wake();
  }

  @override
  void hold() {
    if (!mounted) return;
    setState(() => _held = true);
    PageArrival.maybeOf(context)?.start(after: 0.3);
  }

  @override
  void runDown() => _start(() {
    _held = false;
    _covered = true;
    _island?.dry(edge: false);
    final island = _island, box = _space.currentContext?.findRenderObject();
    if (island == null || box is! RenderBox) return;
    _column = InkColumn.running(island.size, from: Offset(logoIn(box).center.dx, _padding.top + Space.md * 2 + _markHeight - 2));
  });

  @override
  void sink({double speed = 0}) => _start(() {
    _held = false;
    _covered = true;
    _island?.dry(edge: false);
    _column = _island == null ? null : InkColumn.sinking(_island!.size, speed: speed);
  });

  @override
  void rise() {
    if (!mounted) return;
    PageArrival.maybeOf(context)?.start(after: 0.1);
    _start(() {
      _held = false;
      _rising = 0;
      _island?.dry();
    });
  }

  double get _shown => _held ? 0 : _rising == null ? 1 : inkSegment(_rising!, 0, 0.4);
  double get _lower => _rising == null ? 0 : 14 * (1 - inkEaseOut(inkSegment(_rising!, 0, 0.65)));

  // ---- the look

  /// A window too short for every page scrolls them. One that fits them is not clipped, so the ink under the chosen row
  /// stays whole.
  Widget _rows(BuildContext context, {required bool copy}) {
    final c = context.colors, items = widget.items;
    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, item) in items.indexed) ...[
          if (i > 0) const SizedBox(height: Space.xs),
          if (copy)
            _RowFace(
              data: item,
              icon: AppGlyphIcon(item.icon, color: c.textOnPrimary),
              style: AppText.labelLarge.copyWith(color: c.textOnPrimary),
            )
          else
            SideNavItem(
              data: item,
              selected: i == widget.index,
              onTap: () => widget.onChanged(i),
              index: i,
              selectedIndex: widget.index,
              onInk: _mark == null || DisplayScope.of(context).navigation == NavLook.plain ? null : i == widget.index && !_covered,
              onHover: (over) => _hover(i, over),
            ),
        ],
      ],
    );
    final needed = items.length * Sizes.controlMd + (items.length - 1) * Space.xs;
    return LayoutBuilder(
      builder: (_, box) {
        _rowsHeight = box.maxHeight;
        _scrolls = needed > box.maxHeight;
        if (!_scrolls) return Align(alignment: Alignment.topCenter, child: rows);
        if (!copy) return SingleChildScrollView(controller: _scroll, child: rows);
        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxHeight: double.infinity,
            child: AnimatedBuilder(
              animation: _scroll,
              builder: (_, rows) => Transform.translate(offset: Offset(0, -_scrolled), child: rows),
              child: rows,
            ),
          ),
        );
      },
    );
  }

  /// Paints what belongs to the rows, which may be scrolled.
  void _onRows(Canvas canvas, VoidCallback paint) {
    if (!_scrolls) return paint();
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, _rowsTop, _island!.size.width, _rowsHeight))
      ..translate(0, -_scrolled);
    paint();
    canvas.restore();
  }

  Widget _content(BuildContext context, {bool copy = false}) {
    final c = context.colors, nav = widget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(Space.md),
          child: SizedBox(
            height: _markHeight,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: BrandLockup(key: copy ? null : _lockup, markHeight: _markHeight, color: copy ? c.textOnPrimary : null),
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        Expanded(child: _rows(context, copy: copy)),
        if (nav.profileName != null) ...[
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: Space.sm),
            color: copy ? c.textOnPrimary.withValues(alpha: 0.2) : c.borderDefault,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.sm, Space.md, Space.sm, Space.sm),
            child: Row(
              children: [
                AppAvatar(initials: nav.profileInitials, image: nav.profileImage),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nav.profileName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.labelLarge.copyWith(color: copy ? c.textOnPrimary : c.textPrimary, height: 1.25),
                      ),
                      if (nav.profileRole != null)
                        Text(nav.profileRole!, style: AppText.caption.copyWith(color: copy ? c.textOnPrimary : c.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (DisplayScope.of(context).navigation == NavLook.plain) {
      return Container(
        width: SideNavigation.plainWidth,
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(
          color: c.bgSurface,
          border: BorderDirectional(end: BorderSide(color: c.borderDefault)),
        ),
        child: _content(context),
      );
    }
    const margin = SideNavigation.margin;
    return SizedBox(
      width: SideNavigation.islandWidth,
      child: Padding(
        // More room under the island: its drips hang there.
        padding: const EdgeInsets.fromLTRB(margin, margin, margin, margin + Space.md),
        child: AnimatedBuilder(
          animation: _clock,
          builder: (_, child) => Opacity(
            opacity: _shown,
            child: Transform.translate(offset: Offset(0, _lower), child: child),
          ),
          child: LayoutBuilder(key: _space, builder: _onIsland),
        ),
      ),
    );
  }

  Widget _onIsland(BuildContext context, BoxConstraints box) {
    final c = context.colors, size = box.biggest;
    if (_island?.size != size) {
      _island = InkWetIsland(size: size, wet: 7, drips: const [(at: 0.3, length: 17, width: 8), (at: 0.76, length: 10, width: 6)]);
      _column = null;
    }
    final island = _island!, builds = _column?.builds ?? false;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: InkWetIslandPainter(
            island,
            surface: c.bgSurface,
            ink: c.textBrand,
            splash: AppGlyphIcon.splashFor(c.textBrand),
            column: () => _column,
            marks: _paintMarks,
            repaint: Listenable.merge([_clock, _scroll]),
          ),
          child: ClipPath(
            // Nothing is written yet where there is no island.
            clipper: builds ? _InkClipper(this, whole: true) : null,
            clipBehavior: builds ? Clip.antiAlias : Clip.none,
            child: Padding(padding: _padding, child: _content(context)),
          ),
        ),
        if (_covered) ...[
          IgnorePointer(child: CustomPaint(painter: _CoverPainter(this, ink: c.textBrand))),
          IgnorePointer(
            child: ExcludeSemantics(
              child: ClipPath(
                clipper: _InkClipper(this, whole: false),
                child: AnimatedBuilder(
                  animation: _clock,
                  builder: (_, child) => Opacity(opacity: _column?.written ?? 1, child: child),
                  child: Padding(padding: _padding, child: _content(context, copy: true)),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  static final _washOutline = inkIslandOutline(
    Rect.fromCenter(
      center: Offset.zero,
      width: SideNavigation.islandWidth - SideNavigation.margin * 2 - _padding.horizontal,
      height: Sizes.controlMd,
    ),
    _radius,
    rough: 1.6,
    seed: 5,
    step: 9,
  );

  /// What stands on the island under the writing: the wash under the pointer, and the chosen row's blot at rest.
  void _paintMarks(Canvas canvas, Color ink) => _onRows(canvas, () => _paintRowMarks(canvas, ink));

  void _paintRowMarks(Canvas canvas, Color ink) {
    final x = _island!.size.width / 2, shown = _washShown.x.clamp(0.0, 1.0);
    if (shown > 0.02 && _mark != null) {
      drawInkShape(canvas, [for (final p in _washOutline) p + Offset(x, _washAt.x)], ink.withValues(alpha: 0.085 * shown));
    }
    if (!_covered) _mark?.paint(canvas, x, ink);
  }
}

/// The ink that covers what is written on the island.
class _CoverPainter extends CustomPainter {
  _CoverPainter(this.state, {required this.ink}) : super(repaint: Listenable.merge([state._clock, state._scroll]));

  final SideNavigationState state;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final column = state._column;
    if (state._marked) state._onRows(canvas, () => state._mark!.paint(canvas, size.width / 2, ink));
    if (column != null) state._island!.paintColumn(canvas, column, ink);
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.ink != ink;
}

/// Cuts the writing on the island to what has an island under it ([whole]), or to what has ink under it.
class _InkClipper extends CustomClipper<Path> {
  _InkClipper(this.state, {required this.whole}) : super(reclip: Listenable.merge([state._clock, state._scroll]));

  final SideNavigationState state;
  final bool whole;

  @override
  Path getClip(Size size) {
    final column = state._column, all = Offset.zero & size;
    if (whole) return column == null ? (Path()..addRect(all)) : column.built;
    final path = column?.path ?? Path();
    if (state._marked) {
      var mark = state._mark!.path(size.width / 2).shift(Offset(0, -state._scrolled));
      if (state._scrolls) {
        final rows = Path()..addRect(Rect.fromLTWH(0, SideNavigationState._rowsTop, size.width, state._rowsHeight));
        mark = Path.combine(PathOperation.intersect, mark, rows);
      }
      path.addPath(mark, Offset.zero);
    }
    return path;
  }

  @override
  bool shouldReclip(_InkClipper old) => old.whole != whole;
}

/// What a row of the side navigation shows, wherever it stands.
class _RowFace extends StatelessWidget {
  const _RowFace({required this.data, required this.icon, required this.style});

  final SideNavItemData data;
  final Widget icon;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Sizes.controlMd,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.md),
      child: Row(
        children: [
          icon,
          const SizedBox(width: Space.md),
          Expanded(child: Text(data.label, style: style)),
          if (data.count != null) CountBadge(data.count!),
        ],
      ),
    ),
  );
}

/// One row of the side navigation. The chosen one stands on a blot of ink on the island, on a tinted ground in the plain
/// column.
class SideNavItem extends StatefulWidget {
  const SideNavItem({
    super.key,
    required this.data,
    required this.selected,
    required this.onTap,
    this.index,
    this.selectedIndex,
    this.onInk,
    this.onHover,
  });

  final SideNavItemData data;
  final bool selected;
  final VoidCallback onTap;

  /// This row's place in the list and the selected row's, so the icon's plate arrives from the row selected before.
  final int? index;
  final int? selectedIndex;

  /// Whether there is ink under this row, where the island paints the blot and the pointer's wash; null where the row
  /// draws its own.
  final bool? onInk;
  final ValueChanged<bool>? onHover;

  @override
  State<SideNavItem> createState() => _SideNavItemState();
}

class _SideNavItemState extends State<SideNavItem> {
  bool _hover = false;

  void _over(bool over) {
    setState(() => _hover = over);
    widget.onHover?.call(over);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = widget.selected, own = widget.onInk == null;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final island = DisplayScope.of(context).navigation == NavLook.ink;
    final lit = widget.onInk ?? selected, onMark = island ? c.textOnPrimary : c.textBrand;
    return MouseRegion(
      onEnter: (_) => _over(true),
      onExit: (_) => _over(false),
      child: Pressable(
        onTap: widget.onTap,
        borderRadius: Radii.lg,
        semanticLabel: widget.data.label,
        hoverTint: false,
        builder: (_, pressed) {
          final face = _RowFace(
            data: widget.data,
            icon: InkNavGlyph(
              glyph: widget.data.icon,
              index: widget.index ?? (selected ? 0 : 1),
              selectedIndex: widget.selectedIndex ?? 0,
              axis: Axis.vertical,
              color: lit ? onMark : (island ? c.textBrand : c.iconSecondary),
            ),
            style: (selected ? AppText.labelLarge : AppText.bodyMedium).copyWith(color: lit ? onMark : c.textSecondary),
          );
          if (!own) return face;
          final row = DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? (island ? null : c.bgAccentSubtle) : (_hover || pressed ? c.bgSubtle : null),
              borderRadius: Radii.circular(island ? Radii.lg : Radii.md),
            ),
            child: face,
          );
          if (!island) return row;
          // The chosen row stands on a blot of ink, which soaks in when the row is picked.
          return TweenAnimationBuilder<double>(
            tween: Tween(end: selected ? 1 : 0),
            duration: reduced ? Duration.zero : InkNavGlyph.duration,
            curve: Curves.easeOutCubic,
            builder: (context, shown, row) => CustomPaint(
              painter: InkBlotPainter(color: c.textBrand, radius: 20, seed: 3.0 + (widget.index ?? 0), fleck: false, shown: shown),
              child: row,
            ),
            child: row,
          );
        },
      ),
    );
  }
}
