import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../destinations.dart';

/// What the "More" sheet shows, in order. A group answers one question; the settings stand alone at the end.
const _groups = <(String?, List<String>)>[
  (null, [Paths.notifications, Paths.customers, Paths.payments]),
  ('הסטודיו', [Paths.team, Paths.closures, Paths.waitlist, Paths.analytics]),
  (null, [Paths.settings]),
];

/// The sheet behind the "More" tab: every page that is not a tab, grouped, with the unread count on the notifications and
/// the setup steps left on the settings. The admins' pages are listed for an [admin] only.
Future<Destination?> showMoreSheet(
  BuildContext context, {
  Destination? selected,
  int unreadNotifications = 0,
  int? setupCount,
  bool admin = false,
}) => showAppSheet<Destination>(
  context,
  body: Builder(
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (title, paths) in _groups) ...[
          if (title != null)
            Padding(
              padding: sheetContext.onPhone ? const EdgeInsets.only(top: Space.lg) : const EdgeInsets.fromLTRB(Space.sm, Space.lg, Space.sm, Space.sm),
              child: sheetContext.onPhone
                  ? SectionHeader(title: title)
                  : Text(title, style: AppText.labelSmall.copyWith(color: sheetContext.colors.textSecondary)),
            )
          else
            const SizedBox(height: Space.lg),
          _Group(
            children: [
              for (final d in moreDestinations.where((d) => paths.contains(d.path) && (admin || !d.adminOnly)).toList()..sort((a, b) => paths.indexOf(a.path) - paths.indexOf(b.path)))
                _MoreRow(
                  destination: d,
                  selected: selected?.path == d.path,
                  count: switch (d.path) {
                    Paths.notifications when unreadNotifications > 0 => unreadNotifications,
                    // Steps left in the current setup stage.
                    Paths.settings => setupCount,
                    _ => null,
                  },
                ),
            ],
          ),
        ],
      ],
    ),
  ),
);

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: groupFrame(context),
      child: ClipRRect(
        borderRadius: Radii.circular(context.onPhone && !phoneGroupsRaised ? 0 : Radii.lg),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Container(height: 1, margin: EdgeInsetsDirectional.only(start: context.onPhone && !phoneGroupsRaised ? 0 : 64), color: c.borderDefault),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.destination, required this.selected, this.count});

  final Destination destination;
  final bool selected;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tile = DisplayScope.of(context).icons == IconLook.regular;
    return Pressable(
      onTap: () => Navigator.of(context, rootNavigator: true).pop(destination),
      semanticLabel: destination.label,
      builder: (_, pressed) => Container(
        height: 56,
        padding: EdgeInsets.symmetric(horizontal: context.onPhone && !phoneGroupsRaised ? 0 : Space.md),
        color: pressed ? c.bgSubtle : Colors.transparent,
        child: Row(
          children: [
            // The icon stands on the row itself, in ink with its splash of paint, as on the navigation bar; without ink it
            // has a tile of its own.
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: tile && !context.onPhone
                  ? BoxDecoration(color: selected ? c.bgAccentSubtle : c.bgSubtle, borderRadius: Radii.circular(Radii.md))
                  : null,
              child: AppGlyphIcon(
                destination.icon,
                size: context.onPhone ? 26 : tile ? 20 : 22,
                color: selected
                    ? c.textBrand
                    : tile && !context.onPhone
                    ? c.iconSecondary
                    : c.iconPrimary,
              ),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Text(
                destination.label,
                style: context.onPhone
                    ? AppText.labelLarge.copyWith(color: selected ? c.textBrand : c.textPrimary)
                    : AppText.bodyMedium.copyWith(
                        color: c.textPrimary,
                        fontWeight: selected ? FontWeight.w600 : null,
                      ),
              ),
            ),
            if (count != null) ...[CountBadge(count!), const SizedBox(width: Space.sm)],
            AppGlyphIcon(AppIcons.forward, size: 20, color: c.iconSecondary),
          ],
        ),
      ),
    );
  }
}
