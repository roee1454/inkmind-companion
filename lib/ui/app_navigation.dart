import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_avatar.dart';
import 'app_badge.dart';
import 'brand/logo_mark.dart';
import 'app_glyph.dart';
import 'app_bottom_nav.dart' show AppBottomNav;
import 'brand/ink_curtain.dart';
import 'motion/ink_island.dart';
import 'motion/ink_nav_glyph.dart';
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

/// Desktop side navigation: brand, items, profile at the bottom, on an island of ink floating beside the page (the
/// computer's form of [AppBottomNav]). The chosen row stands on a light blot.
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
    this.width = defaultWidth,
  });

  /// The island with the page showing around it.
  static const double defaultWidth = 264;

  /// The page shows this much around the island.
  static const double margin = 16;

  final List<SideNavItemData> items;
  final int index;
  final ValueChanged<int> onChanged;
  final String? profileName;
  final String? profileRole;
  final String? profileInitials;
  final ImageProvider? profileImage;
  final double width;

  @override
  Widget build(BuildContext context) {
    final curtain = inkCurtainColors(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      width: width,
      child: Padding(
        // More room under the island: its drip hangs there.
        padding: const EdgeInsets.fromLTRB(margin, margin, margin, margin + Space.sm),
        child: CustomPaint(
          painter: InkIslandPainter(ink: curtain.ink, splash: curtain.splash, dripAt: rtl ? 0.72 : 0.28, dripLength: 14, dripWidth: 7, floats: true),
          child: Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, Space.md),
                  child: Align(alignment: AlignmentDirectional.centerStart, child: BrandLockup(markHeight: 32, color: AppBottomNav.onInk)),
                ),
                const SizedBox(height: Space.sm),
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: Space.xs),
                  SideNavItem(data: items[i], selected: i == index, onTap: () => onChanged(i), index: i, selectedIndex: index),
                ],
                const Spacer(),
                if (profileName != null) ...[
                  Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.sm), color: AppBottomNav.onInkQuiet.withValues(alpha: 0.24)),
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
                              Text(profileName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: AppBottomNav.onInk, height: 1.25)),
                              if (profileRole != null)
                                Text(profileRole!, style: AppText.caption.copyWith(color: AppBottomNav.onInkQuiet)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of the side navigation, standing on its ink: light when it is not chosen, on a light blot when it is.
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
    final selected = widget.selected;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final lit = !selected && _hover;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Pressable(
        onTap: widget.onTap,
        borderRadius: Radii.lg,
        semanticLabel: widget.data.label,
        hoverTint: false,
        // The chosen row stands on a blot of light ink, which soaks in when the row is picked.
        builder: (_, pressed) => TweenAnimationBuilder<double>(
          tween: Tween(end: selected ? 1 : 0),
          duration: reduced ? Duration.zero : InkNavGlyph.duration,
          curve: Curves.easeOutCubic,
          builder: (context, shown, row) => CustomPaint(
            painter: InkBlotPainter(color: AppBottomNav.blotColor, radius: 20, seed: 3.0 + (widget.index ?? 0), fleck: false, shown: shown),
            child: row,
          ),
          child: Container(
            height: Sizes.controlMd,
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            decoration: BoxDecoration(
              color: lit || (!selected && pressed) ? AppBottomNav.onInk.withValues(alpha: 0.1) : Colors.transparent,
              borderRadius: Radii.circular(Radii.lg),
            ),
            child: Row(
              children: [
                InkNavGlyph(
                  glyph: widget.data.icon,
                  index: widget.index ?? (selected ? 0 : 1),
                  selectedIndex: widget.selectedIndex ?? 0,
                  axis: Axis.vertical,
                  color: selected ? AppBottomNav.onBlot : AppBottomNav.onInk,
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(
                    widget.data.label,
                    style: (selected ? AppText.labelLarge : AppText.bodyMedium).copyWith(
                      color: selected ? AppBottomNav.onBlot : AppBottomNav.onInkQuiet,
                    ),
                  ),
                ),
                if (widget.data.count != null) CountBadge(widget.data.count!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
