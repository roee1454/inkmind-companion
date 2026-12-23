import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_avatar.dart';
import 'brand/logo_mark.dart';
import 'app_glyph.dart';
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
