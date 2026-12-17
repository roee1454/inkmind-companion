import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
import 'app_icons.dart';
import 'app_overlays.dart';
import 'pressable.dart';

/// One action in a menu or action sheet.
class AppMenuEntry {
  const AppMenuEntry({
    required this.label,
    required this.onSelected,
    this.icon,
    this.danger = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onSelected;
  final IconData? icon;

  /// Destructive action: red, and set apart by a divider.
  final bool danger;
  final bool enabled;
}

/// A row with an optional icon and a label.
class AppMenuItem extends StatelessWidget {
  const AppMenuItem({
    super.key,
    required this.entry,
    this.height = 48,
    this.onTap,
  });

  final AppMenuEntry entry;
  final double height;

  /// Overrides the entry's own callback (used to close the menu first).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = !entry.enabled
        ? c.textDisabled
        : entry.danger
        ? c.textDanger
        : c.textPrimary;
    return Pressable(
      onTap: entry.enabled ? (onTap ?? entry.onSelected) : null,
      borderRadius: Radii.sm,
      semanticLabel: entry.label,
      builder: (_, pressed) => Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : Colors.transparent,
          borderRadius: Radii.circular(Radii.sm),
        ),
        child: Row(
          children: [
            if (entry.icon != null) ...[
              Icon(entry.icon, color: color),
              const SizedBox(width: Space.md),
            ],
            Expanded(
              child: Text(
                entry.label,
                style: AppText.bodyMedium.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Button that opens a popup menu anchored to it. [builder] draws the trigger.
class AppMenuButton extends StatefulWidget {
  const AppMenuButton({
    super.key,
    required this.entries,
    required this.builder,
  });

  final List<AppMenuEntry> entries;
  final Widget Function(BuildContext context, VoidCallback toggle) builder;

  @override
  State<AppMenuButton> createState() => _AppMenuButtonState();
}

class _AppMenuButtonState extends State<AppMenuButton> {
  final MenuController _controller = MenuController();

  /// A menu hangs from one edge of its trigger and grows away from it, so it must hang from the edge nearer the side of the
  /// screen, or it does not fit and is pushed sideways until it no longer lines up with the trigger. In right-to-left that is
  /// the right edge for a trigger on the right half; for one on the left half the menu is put by hand with its left edge on the
  /// trigger's, and grows inward.
  void _toggle() {
    if (_controller.isOpen) return _controller.close();
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      final onLeftHalf =
          box.localToGlobal(box.size.center(Offset.zero)).dx <
          MediaQuery.sizeOf(context).width / 2;
      final rtl = Directionality.of(context) == TextDirection.rtl;
      if (onLeftHalf == rtl) {
        return _controller.open(position: Offset(0, box.size.height + _gap));
      }
    }
    _controller.open();
  }

  static const double _gap = Space.xs;
  static const double _minItemWidth = 208;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MenuAnchor(
      controller: _controller,
      alignmentOffset: const Offset(0, _gap),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.bgSurface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
        shadowColor: WidgetStatePropertyAll(
          const Color(0xFF0A1F4D).withValues(alpha: 0.18),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(Space.sm)),
        // Under the trigger, hanging from its start edge (not beside it).
        alignment: AlignmentDirectional.bottomStart,
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: Radii.circular(Radii.md),
            side: BorderSide(color: c.borderDefault),
          ),
        ),
      ),
      menuChildren: [
        for (var i = 0; i < widget.entries.length; i++) ...[
          if (widget.entries[i].danger && i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Container(height: 1, color: c.borderDefault),
            ),
          // The panel is as wide as its widest entry; this is the least width it gets. (`MenuStyle.minimumSize` does not size the
          // panel itself, it leaves a gap on one side that throws off its alignment with the trigger.)
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _minItemWidth),
            child: AppMenuItem(
              entry: widget.entries[i],
              onTap: () {
                _controller.close();
                widget.entries[i].onSelected();
              },
            ),
          ),
        ],
      ],
      builder: (context, controller, _) => widget.builder(context, _toggle),
    );
  }
}

/// Bottom sheet listing actions: a title, one row per action (icon in a soft tile, label, chevron), a destructive action set
/// apart at the end, and a close button pinned underneath.
Future<void> showAppActionSheet(
  BuildContext context, {
  required List<AppMenuEntry> entries,
  String? title,
  String? subtitle,
  String closeLabel = 'סגירה',
}) {
  return showAppSheet<void>(
    context,
    title: title,
    subtitle: subtitle,
    body: Builder(
      builder: (sheetContext) {
        final c = sheetContext.colors;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              if (entries[i].danger && i > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.sm),
                  child: Container(height: 1, color: c.borderDefault),
                ),
              _ActionRow(
                entry: entries[i],
                onTap: () {
                  Navigator.of(sheetContext, rootNavigator: true).pop();
                  entries[i].onSelected();
                },
              ),
            ],
          ],
        );
      },
    ),
    footer: Builder(
      builder: (sheetContext) => AppButton(
        label: closeLabel,
        style: AppButtonStyle.secondary,
        expand: true,
        onPressed: () => Navigator.of(sheetContext, rootNavigator: true).pop(),
      ),
    ),
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.entry, required this.onTap});

  final AppMenuEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = !entry.enabled
        ? c.textDisabled
        : entry.danger
        ? c.textDanger
        : c.textPrimary;
    return Pressable(
      onTap: entry.enabled ? onTap : null,
      borderRadius: Radii.md,
      semanticLabel: entry.label,
      builder: (_, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xs),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : Colors.transparent,
          borderRadius: Radii.circular(Radii.md),
        ),
        child: Row(
          children: [
            if (entry.icon != null) ...[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: entry.danger ? c.bgDangerSubtle : c.bgSubtle,
                  borderRadius: Radii.circular(Radii.md),
                ),
                child: Icon(entry.icon, size: 22, color: entry.danger || !entry.enabled ? color : c.iconPrimary),
              ),
              const SizedBox(width: Space.md),
            ],
            Expanded(
              child: Text(entry.label, style: AppText.bodyMedium.copyWith(color: color)),
            ),
            if (!entry.danger) Icon(AppIcons.forward, size: 20, color: c.iconSecondary),
          ],
        ),
      ),
    );
  }
}

/// A choice in a header, shown as a pill with its current value that opens the list: a filter beside a title, the month
/// of a report.
class AppMenuPill extends StatelessWidget {
  const AppMenuPill({super.key, required this.label, required this.entries, required this.semanticLabel});

  final String label;
  final List<AppMenuEntry> entries;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppMenuButton(
      entries: entries,
      builder: (context, toggle) => Pressable(
        onTap: toggle,
        borderRadius: Radii.full,
        semanticLabel: semanticLabel,
        builder: (_, _) => Container(
          height: 34,
          padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.sm),
          decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.full)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textBrand)),
              ),
              const SizedBox(width: 2),
              Icon(AppIcons.chevronDown, size: 18, color: c.textBrand),
            ],
          ),
        ),
      ),
    );
  }
}
