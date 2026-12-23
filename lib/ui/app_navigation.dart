import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_avatar.dart';
import 'app_badge.dart';
import 'brand/logo_mark.dart';
import 'app_glyph.dart';
import 'motion/ink_island.dart';
import 'motion/ink_live.dart';
import 'motion/ink_nav_glyph.dart';
import 'motion/ink_wet_island.dart';
import 'pressable.dart';

class NavLinkData {
  const NavLinkData({required this.label, this.icon});

  final String label;
  final AppGlyph? icon;
}

/// Top bar link of the desktop layout: label with a 3px underline when current.
class NavLink extends StatefulWidget {
  const NavLink({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Pressable(
        onTap: widget.onTap,
        borderRadius: Radii.none,
        semanticLabel: widget.label,
        hoverTint: false,
        builder: (_, _) => Container(
          height: 64,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.selected
                    ? c.borderFocus
                    : _hover
                    ? c.borderDefault
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: AppText.labelLarge.copyWith(color: widget.selected ? c.textBrand : c.textSecondary),
          ),
        ),
      ),
    );
  }
}

/// Desktop top bar: brand, links, then actions (search, bell, profile).
class TopNavbar extends StatelessWidget {
  const TopNavbar({
    super.key,
    required this.links,
    required this.index,
    required this.onChanged,
    this.actions = const [],
    this.profileInitials,
  });

  final List<NavLinkData> links;
  final int index;
  final ValueChanged<int> onChanged;
  final List<Widget> actions;
  final String? profileInitials;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: Space.xl),
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(bottom: BorderSide(color: c.borderDefault)),
      ),
      child: Row(
        children: [
          const BrandLockup(),
          const SizedBox(width: Space.xxl),
          // Links scroll sideways when the window is narrower than the bar needs.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < links.length; i++)
                    NavLink(label: links[i].label, selected: i == index, onTap: () => onChanged(i)),
                ],
              ),
            ),
          ),
          ...actions,
          if (profileInitials != null) ...[
            const SizedBox(width: Space.sm),
            AppAvatar(initials: profileInitials, size: AvatarSize.small),
          ],
        ],
      ),
    );
  }
}

class SideNavItemData {
  const SideNavItemData({required this.icon, required this.label, this.count});

  final AppGlyph icon;
  final String label;

  /// Unread or waiting items, shown as a badge at the end of the row; null shows none.
  final int? count;
}

/// Desktop side navigation: brand, items, profile at the bottom. The computer's form of [AppBottomNav], and white like it
/// in both looks: a plain column at the window's edge, or an island beside the page whose lower edge is wet with ink,
/// where the chosen row stands on a blot.
class SideNavigation extends StatelessWidget {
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

  final List<SideNavItemData> items;
  final int index;
  final ValueChanged<int> onChanged;
  final String? profileName;
  final String? profileRole;
  final String? profileInitials;
  final ImageProvider? profileImage;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.all(Space.md),
          child: Align(alignment: AlignmentDirectional.centerStart, child: BrandLockup(markHeight: 32)),
        ),
        const SizedBox(height: Space.sm),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final pages = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: Space.xs),
                    SideNavItem(data: items[i], selected: i == index, onTap: () => onChanged(i), index: i, selectedIndex: index),
                  ],
                ],
              );
              // A window too short for every page scrolls them. One that fits them is not clipped, so the ink under the
              // chosen row stays whole.
              final needed = items.length * Sizes.controlMd + (items.length - 1) * Space.xs;
              return needed <= box.maxHeight ? Align(alignment: Alignment.topCenter, child: pages) : SingleChildScrollView(child: pages);
            },
          ),
        ),
        if (profileName != null) ...[
          Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.sm), color: c.borderDefault),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.sm, Space.md, Space.sm, Space.sm),
            child: Row(
              children: [
                AppAvatar(initials: profileInitials, image: profileImage),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profileName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.25)),
                      if (profileRole != null) Text(profileRole!, style: AppText.caption.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
    if (DisplayScope.of(context).navigation == NavLook.plain) {
      return Container(
        width: plainWidth,
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(
          color: c.bgSurface,
          border: BorderDirectional(end: BorderSide(color: c.borderDefault)),
        ),
        child: content,
      );
    }
    return SizedBox(
      width: islandWidth,
      child: Padding(
        // More room under the island: its drips hang there.
        padding: const EdgeInsets.fromLTRB(margin, margin, margin, margin + Space.md),
        child: _SideIsland(
          index: index,
          // The profile stands clear of the wet edge.
          child: Padding(padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, Space.lg), child: content),
        ),
      ),
    );
  }
}

/// The white island of the side navigation; its wet edge answers when another row is chosen.
class _SideIsland extends StatefulWidget {
  const _SideIsland({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_SideIsland> createState() => _SideIslandState();
}

class _SideIslandState extends State<_SideIsland> with SingleTickerProviderStateMixin {
  late final _clock = InkClock(this, (dt) => _island?.step(dt) ?? false);
  InkWetIsland? _island;

  @override
  void didUpdateWidget(_SideIsland old) {
    super.didUpdateWidget(old);
    final island = _island, look = DisplayScope.of(context).components;
    if (old.index == widget.index || island == null || !look.flows || MediaQuery.disableAnimationsOf(context)) return;
    island.knock(from: island.size.width * 0.75, to: island.size.width * 0.3, look: look);
    _clock.wake();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        if (_island?.size != size) {
          _island = InkWetIsland(size: size, wet: 7, drips: const [(at: 0.3, length: 17, width: 8), (at: 0.76, length: 10, width: 6)]);
        }
        return CustomPaint(
          painter: InkWetIslandPainter(
            _island!,
            surface: c.bgSurface,
            ink: c.textBrand,
            splash: AppGlyphIcon.splashFor(c.textBrand),
            repaint: _clock,
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// One row of the side navigation. The chosen one stands on a blot of ink on the island, on a tinted ground in the plain
/// column.
class SideNavItem extends StatefulWidget {
  const SideNavItem({super.key, required this.data, required this.selected, required this.onTap, this.index, this.selectedIndex});

  final SideNavItemData data;
  final bool selected;
  final VoidCallback onTap;

  /// This row's place in the list and the selected row's, so the icon's plate arrives from the row selected before.
  final int? index;
  final int? selectedIndex;

  @override
  State<SideNavItem> createState() => _SideNavItemState();
}

class _SideNavItemState extends State<SideNavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = widget.selected;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final island = DisplayScope.of(context).navigation == NavLook.ink;
    final onMark = island ? c.textOnPrimary : c.textBrand;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Pressable(
        onTap: widget.onTap,
        borderRadius: Radii.lg,
        semanticLabel: widget.data.label,
        hoverTint: false,
        builder: (_, pressed) {
          final row = Container(
            height: Sizes.controlMd,
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            decoration: BoxDecoration(
              color: selected ? (island ? null : c.bgAccentSubtle) : (_hover || pressed ? c.bgSubtle : null),
              borderRadius: Radii.circular(island ? Radii.lg : Radii.md),
            ),
            child: Row(
              children: [
                InkNavGlyph(
                  glyph: widget.data.icon,
                  index: widget.index ?? (selected ? 0 : 1),
                  selectedIndex: widget.selectedIndex ?? 0,
                  axis: Axis.vertical,
                  color: selected ? onMark : (island ? c.textBrand : c.iconSecondary),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(
                    widget.data.label,
                    style: (selected ? AppText.labelLarge : AppText.bodyMedium).copyWith(color: selected ? onMark : c.textSecondary),
                  ),
                ),
                if (widget.data.count != null) CountBadge(widget.data.count!),
              ],
            ),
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
