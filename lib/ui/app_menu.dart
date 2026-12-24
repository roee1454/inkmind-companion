import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show BrowserContextMenu, Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_button.dart';
import 'app_desk.dart';
import 'app_icons.dart';
import 'app_feedback.dart';
import 'app_overlays.dart';
import 'pressable.dart';
import 'app_glyph.dart';

/// One action in a menu or action sheet.
class AppMenuEntry {
  const AppMenuEntry({
    required this.label,
    required this.onSelected,
    this.icon,
    this.danger = false,
    this.enabled = true,
    this.checked = false,
    this.detail,
  });

  final String label;
  final VoidCallback onSelected;
  final AppGlyph? icon;

  /// Destructive action: red, and set apart by a divider.
  final bool danger;
  final bool enabled;

  /// The chosen one of a list of values: bold, with a check at its end, so the names stay in line.
  final bool checked;

  /// A quiet line under the label that says what choosing it means. The menu then needs a [AppMenuButton.width], where the
  /// line wraps.
  final String? detail;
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
    final desk = context.onDesk;
    final row = Pressable(
      onTap: entry.enabled ? (onTap ?? entry.onSelected) : null,
      borderRadius: desk ? Radii.md : Radii.sm,
      semanticLabel: entry.label,
      builder: (_, pressed) => Container(
        height: entry.detail != null ? null : desk ? 42 : height,
        padding: EdgeInsets.symmetric(horizontal: desk ? Space.md : Space.lg, vertical: entry.detail == null ? 0 : Space.sm),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : Colors.transparent,
          borderRadius: Radii.circular(desk ? Radii.md : Radii.sm),
        ),
        child: Row(
          children: [
            if (entry.icon != null) ...[
              AppGlyphIcon(entry.icon!, size: desk ? 20 : Sizes.iconMd, color: color),
              SizedBox(width: desk ? 10 : Space.md),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.label,
                    style: AppText.bodyMedium.copyWith(color: color, fontWeight: entry.checked || entry.detail != null ? FontWeight.w600 : null),
                  ),
                  if (entry.detail != null) Text(entry.detail!, style: AppText.caption.copyWith(color: entry.enabled ? c.textSecondary : c.textDisabled)),
                ],
              ),
            ),
            if (entry.checked) ...[const SizedBox(width: Space.sm), AppGlyphIcon(AppIcons.check, size: 20, color: c.textBrand)],
          ],
        ),
      ),
    );
    return entry.checked ? Semantics(selected: true, child: row) : row;
  }
}

/// Button that opens a popup menu anchored to it. [builder] draws the trigger.
class AppMenuButton extends StatefulWidget {
  const AppMenuButton({
    super.key,
    required this.entries,
    required this.builder,
    this.width,
  });

  final List<AppMenuEntry> entries;
  final Widget Function(BuildContext context, VoidCallback toggle) builder;

  /// How wide the open menu is, for one that hangs under a field; null makes it as wide as its longest entry.
  final double? width;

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

  @override
  Widget build(BuildContext context) => MenuAnchor(
    controller: _controller,
    alignmentOffset: const Offset(0, _gap),
    style: floatingMenuStyle(context),
    menuChildren: _menuItems(context, widget.entries, _controller, width: widget.width == null ? null : widget.width! - 2 * Space.sm),
    // The tip that names the trigger would lie over the menu it opened.
    builder: (context, controller, _) => TooltipVisibility(visible: !controller.isOpen || !context.onDesk, child: Builder(builder: (context) => widget.builder(context, _toggle))),
  );
}

/// The look of every menu, and of the card a field opens ([AppPopover]): a white panel with a soft shadow and a hairline
/// border, under its trigger or at the pointer.
MenuStyle floatingMenuStyle(BuildContext context, {double padding = Space.sm}) {
  final c = context.colors;
  final desk = context.onDesk;
  return MenuStyle(
    backgroundColor: WidgetStatePropertyAll(c.bgSurface),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    elevation: WidgetStatePropertyAll(desk ? 16 : 8),
    shadowColor: WidgetStatePropertyAll(
      const Color(0xFF0A1F4D).withValues(alpha: desk ? 0.4 : 0.18),
    ),
    padding: WidgetStatePropertyAll(EdgeInsets.all(padding)),
    // Under the trigger, hanging from its start edge (not beside it).
    alignment: AlignmentDirectional.bottomStart,
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: Radii.circular(desk ? 18 : Radii.md),
        side: BorderSide(color: desk ? c.borderHair : c.borderDefault),
      ),
    ),
  );
}

/// The least width of a menu panel.
const double _menuMinItemWidth = 208;

/// One row per entry, a divider before the destructive ones; a tap closes the menu and runs the entry.
List<Widget> _menuItems(BuildContext context, List<AppMenuEntry> entries, MenuController controller, {double? width}) => [
    // The keys go to the open menu: Escape closes it and the arrows walk in it, also when a mouse opened it.
    if (context.onDesk) const Focus(autofocus: true, includeSemantics: false, child: SizedBox(width: _menuMinItemWidth)),
    for (var i = 0; i < entries.length; i++) ...[
      if (entries[i].danger && i > 0)
        Padding(
          padding: EdgeInsets.symmetric(vertical: context.onDesk ? 6 : Space.xs, horizontal: context.onDesk ? Space.md : 0),
          child: Container(height: 1, color: context.onDesk ? context.colors.borderHair : context.colors.borderDefault),
        ),
      // The panel is as wide as its widest entry; this is the least width it gets. (`MenuStyle.minimumSize` does not size the
      // panel itself, it leaves a gap on one side that throws off its alignment with the trigger.)
      ConstrainedBox(
        constraints: width == null ? const BoxConstraints(minWidth: _menuMinItemWidth) : BoxConstraints.tightFor(width: width),
        child: AppMenuItem(
          entry: entries[i],
          onTap: () {
            controller.close();
            entries[i].onSelected();
          },
        ),
      ),
    ],
  ];

/// Copies [text] and says so. For "copy phone" in a menu.
Future<void> copyText(BuildContext context, String text, {String done = 'הועתק'}) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) AppToast.show(context, done);
}

/// On a computer, a right click on [child] opens [entries] at the pointer, the way a desktop app does (and the browser's
/// own menu stays away while the pointer is over it). On a phone, or with no entries, it is just [child].
class AppContextMenu extends StatefulWidget {
  const AppContextMenu({super.key, required this.entries, required this.child});

  final List<AppMenuEntry> entries;
  final Widget child;

  @override
  State<AppContextMenu> createState() => _AppContextMenuState();
}

class _AppContextMenuState extends State<AppContextMenu> {
  final MenuController _controller = MenuController();

  @override
  Widget build(BuildContext context) {
    if (widget.entries.isEmpty || !AppMotion.isWide(context)) return widget.child;
    return MouseRegion(
      onEnter: (_) => _browserMenu(false),
      onExit: (_) => _browserMenu(true),
      child: MenuAnchor(
        controller: _controller,
        style: floatingMenuStyle(context),
        menuChildren: _menuItems(context, widget.entries, _controller),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onSecondaryTapUp: (d) => _controller.open(position: d.localPosition),
          child: widget.child,
        ),
      ),
    );
  }

  static void _browserMenu(bool on) {
    if (!kIsWeb) return;
    on ? BrowserContextMenu.enableContextMenu() : BrowserContextMenu.disableContextMenu();
  }
}

/// Bottom sheet listing actions: a title, one row per action (icon in a soft tile, label, chevron), a destructive action set
/// apart at the end, and a close button pinned underneath. On a computer it is a small dialog of plain rows, closed by its
/// own close button.
Future<void> showAppActionSheet(
  BuildContext context, {
  required List<AppMenuEntry> entries,
  String? title,
  String? subtitle,
  String closeLabel = 'סגירה',
}) {
  final wide = AppMotion.isWide(context);
  return showAppSheet<void>(
    context,
    title: title,
    subtitle: subtitle,
    dialogWidth: kSmallDialogWidth,
    rows: true,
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
    footer: wide && title != null
        ? null
        : Builder(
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
    if (context.onDesk) {
      return Pressable(
        onTap: entry.enabled ? onTap : null,
        borderRadius: Radii.inner,
        motion: PressMotion.none,
        semanticLabel: entry.label,
        builder: (_, pressed) => Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(color: pressed ? c.bgSubtle : Colors.transparent, borderRadius: Radii.circular(Radii.inner)),
          child: Row(
            spacing: Space.md,
            children: [
              if (entry.icon != null) AppGlyphIcon(entry.icon!, size: 20, color: entry.danger || !entry.enabled ? color : c.iconPrimary),
              Expanded(child: Text(entry.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: color))),
            ],
          ),
        ),
      );
    }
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
              // On a phone the icon stands on the sheet itself.
              Container(
                width: context.onPhone ? 28 : 40,
                height: 40,
                alignment: Alignment.center,
                decoration: context.onPhone
                    ? null
                    : BoxDecoration(
                        color: entry.danger ? c.bgDangerSubtle : c.bgSubtle,
                        borderRadius: Radii.circular(Radii.md),
                      ),
                child: AppGlyphIcon(entry.icon!, size: context.onPhone ? 26 : 22, color: entry.danger || !entry.enabled ? color : context.onPhone ? c.textBrand : c.iconPrimary),
              ),
              const SizedBox(width: Space.md),
            ],
            Expanded(
              child: Text(entry.label, style: (context.onPhone ? AppText.labelLarge : AppText.bodyMedium).copyWith(color: color)),
            ),
            if (!entry.danger) AppGlyphIcon(AppIcons.forward, size: 20, color: c.iconSecondary),
          ],
        ),
      ),
    );
  }
}

/// A choice in a header, shown as a pill with its current value that opens the list: a filter beside a title, the month
/// of a report.
class AppMenuPill extends StatelessWidget {
  const AppMenuPill({super.key, required this.label, required this.entries, required this.semanticLabel, this.busy = false}) : prefix = null, changed = false, _quiet = false;

  /// For the line under a list's search on a computer: words without a frame, "filter: all". One that is not at its usual
  /// value ([changed]) is tinted, so that a short list is not taken for the whole one.
  const AppMenuPill.quiet({super.key, required this.label, required this.entries, required this.semanticLabel, this.prefix, this.changed = false}) : busy = false, _quiet = true;

  final String label;
  final List<AppMenuEntry> entries;
  final String semanticLabel;

  /// What is being chosen, in quieter words before the value.
  final String? prefix;
  final bool changed;

  /// The chosen value is on its way: a small sign before its name.
  final bool busy;
  final bool _quiet;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (_quiet) return _quietPill(context, c);
    // On a computer no chips: it is a small button like the ones it stands beside.
    final desk = context.onDesk;
    return AppMenuButton(
      entries: entries,
      builder: (context, toggle) => Pressable(
        onTap: toggle,
        borderRadius: Radii.full,
        semanticLabel: semanticLabel,
        builder: (_, _) => Container(
          height: desk ? 36 : 34,
          padding: EdgeInsetsDirectional.only(start: desk ? 14 : Space.md, end: desk ? Space.md : Space.sm),
          decoration: desk
              ? BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(Radii.full), border: Border.all(color: c.borderDefault))
              : BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.full)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy) ...[const AppSpinner(), const SizedBox(width: Space.sm)],
              Flexible(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textBrand)),
              ),
              SizedBox(width: desk ? Space.sm : 2),
              AppGlyphIcon(AppIcons.chevronDown, size: 18, color: desk ? c.iconSecondary : c.textBrand),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quietPill(BuildContext context, AppColors c) => AppMenuButton(
    entries: entries,
    builder: (_, toggle) => Pressable(
      onTap: toggle,
      borderRadius: Radii.full,
      semanticLabel: semanticLabel,
      builder: (_, pressed) => Container(
        height: 34,
        padding: EdgeInsetsDirectional.only(start: changed ? Space.md : Space.xs, end: changed ? Space.sm : 0),
        decoration: BoxDecoration(
          color: changed ? c.bgAccentSubtle : pressed ? c.bgSubtle : Colors.transparent,
          borderRadius: Radii.circular(Radii.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              // The button's own name already says it.
              child: ExcludeSemantics(
                child: Text.rich(
                  TextSpan(
                    text: prefix == null ? null : '$prefix ',
                    children: [
                      TextSpan(text: label, style: AppText.labelMedium.copyWith(color: changed ? c.textLink : c.textPrimary)),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.under.copyWith(color: c.textSecondary),
                ),
              ),
            ),
            const SizedBox(width: Space.xs),
            AppGlyphIcon(AppIcons.chevronDown, size: 18, color: changed ? c.textLink : c.iconSecondary),
          ],
        ),
      ),
    ),
  );
}
