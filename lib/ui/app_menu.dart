import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';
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
  const AppMenuItem({super.key, required this.entry, this.height = 48, this.onTap});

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
              child: Text(entry.label, style: AppText.bodyMedium.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Button that opens a popup menu anchored to it. [builder] draws the trigger.
class AppMenuButton extends StatefulWidget {
  const AppMenuButton({super.key, required this.entries, required this.builder});

  final List<AppMenuEntry> entries;
  final Widget Function(BuildContext context, VoidCallback toggle) builder;

  @override
  State<AppMenuButton> createState() => _AppMenuButtonState();
}

class _AppMenuButtonState extends State<AppMenuButton> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MenuAnchor(
      controller: _controller,
      alignmentOffset: const Offset(0, Space.xs),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.bgSurface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
        shadowColor: WidgetStatePropertyAll(const Color(0xFF0A1F4D).withValues(alpha: 0.18)),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(Space.sm)),
        minimumSize: const WidgetStatePropertyAll(Size(256, 0)),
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
          AppMenuItem(
            entry: widget.entries[i],
            onTap: () {
              _controller.close();
              widget.entries[i].onSelected();
            },
          ),
        ],
      ],
      builder: (context, controller, _) =>
          widget.builder(context, () => controller.isOpen ? controller.close() : controller.open()),
    );
  }
}

/// Bottom sheet listing actions, with a close button pinned underneath.
Future<void> showAppActionSheet(
  BuildContext context, {
  required List<AppMenuEntry> entries,
  String closeLabel = 'סגירה',
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in entries)
            AppMenuItem(
              entry: e,
              height: 56,
              onTap: () {
                Navigator.of(sheetContext).pop();
                e.onSelected();
              },
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.lg),
            child: AppButton(
              label: closeLabel,
              style: AppButtonStyle.secondary,
              expand: true,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ),
        ],
      ),
    ),
  );
}
