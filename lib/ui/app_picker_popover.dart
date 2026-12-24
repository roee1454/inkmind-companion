import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart' show AppIconButton;
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
import 'app_wheel.dart' show hebrewMonths;
import 'pressable.dart';

/// What a computer opens under a field instead of a sheet: a small floating card that closes on a press outside it. The
/// field is [builder]'s, which is told whether the card is open; [panel] is handed the way to close it.
class AppPopover extends StatefulWidget {
  const AppPopover({super.key, required this.builder, required this.panel, this.atEnd = false});

  final Widget Function(BuildContext context, VoidCallback toggle, bool open) builder;
  final Widget Function(BuildContext context, VoidCallback close) panel;

  /// Lined up with the end edge of what opened it, for a button at the end of its row: the card grows back over the row
  /// instead of past it.
  final bool atEnd;

  @override
  State<AppPopover> createState() => _AppPopoverState();
}

class _AppPopoverState extends State<AppPopover> {
  final _menu = MenuController();

  static const double _gap = 6;

  void _toggle() {
    if (_menu.isOpen) return _menu.close();
    final box = context.findRenderObject();
    // A place given by hand is the card's left corner, which is the end only when reading from the right.
    if (widget.atEnd && box is RenderBox && Directionality.of(context) == TextDirection.rtl) return _menu.open(position: Offset(0, box.size.height + _gap));
    _menu.open();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, _gap),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.bgSurface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(12),
        shadowColor: WidgetStatePropertyAll(const Color(0xFF0A1F4D).withValues(alpha: 0.3)),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(14)),
        alignment: AlignmentDirectional.bottomStart,
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: Radii.circular(18), side: BorderSide(color: c.borderHair))),
      ),
      menuChildren: [DeskScope.card(context, child: Builder(builder: (context) => widget.panel(context, _menu.close)))],
      builder: (context, controller, _) => widget.builder(context, _toggle, controller.isOpen),
    );
  }
}

/// One day of the grid.
class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.semanticLabel, required this.onTap, this.selected = false, this.ringed = false});

  static const double extent = 36;

  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;
  final bool selected;

  /// Today, in a month.
  final bool ringed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.md,
        semanticLabel: semanticLabel,
        motion: PressMotion.none,
        builder: (_, pressed) => Container(
          height: extent,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? c.actionPrimary
                : pressed
                ? c.bgSubtle
                : null,
            borderRadius: Radii.circular(Radii.md),
            border: ringed && !selected ? Border.all(color: c.borderStrong) : null,
          ),
          child: Text(
            label,
            style: (selected ? AppText.labelMedium : AppText.bodySmall).copyWith(
              color: selected
                  ? c.textOnPrimary
                  : onTap == null
                  ? c.textDisabled
                  : c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// One month as a calendar page: a press picks the day. The computer's way to pick a date.
class AppDateGrid extends StatefulWidget {
  const AppDateGrid({super.key, required this.value, required this.onChanged, this.first, this.last});

  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  /// The days that can be picked; null for no limit on that side.
  final DateTime? first;
  final DateTime? last;

  static const double width = 292;

  @override
  State<AppDateGrid> createState() => _AppDateGridState();
}

class _AppDateGridState extends State<AppDateGrid> {
  late DateTime _month = DateTime(widget.value.year, widget.value.month);

  @override
  void didUpdateWidget(AppDateGrid old) {
    super.didUpdateWidget(old);
    if (!DateUtils.isSameDay(old.value, widget.value)) _month = DateTime(widget.value.year, widget.value.month);
  }

  bool _may(DateTime day) =>
      (widget.first == null || !day.isBefore(DateUtils.dateOnly(widget.first!))) && (widget.last == null || !day.isAfter(DateUtils.dateOnly(widget.last!)));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final before = DateTime(_month.year, _month.month - 1);
    final after = DateTime(_month.year, _month.month + 1);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = _month.weekday % 7;
    final today = DateTime.now();
    Widget cell(int slot) {
      final n = slot - lead + 1;
      if (n < 1 || n > days) return const SizedBox(height: _Cell.extent);
      final day = DateTime(_month.year, _month.month, n);
      return _Cell(
        label: '$n',
        semanticLabel: '$n ב${hebrewMonths[day.month - 1]}',
        selected: DateUtils.isSameDay(day, widget.value),
        ringed: DateUtils.isSameDay(day, today),
        onTap: _may(day) ? () => widget.onChanged(day) : null,
      );
    }

    return SizedBox(
      width: AppDateGrid.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              AppIconButton(icon: AppIcons.back, semanticLabel: 'החודש הקודם', onPressed: _may(DateTime(_month.year, _month.month, 0)) ? () => setState(() => _month = before) : null),
              Expanded(
                child: Text('${hebrewMonths[_month.month - 1]} ${_month.year}', textAlign: TextAlign.center, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
              ),
              AppIconButton(icon: AppIcons.forward, semanticLabel: 'החודש הבא', onPressed: _may(after) ? () => setState(() => _month = after) : null),
            ],
          ),
          const SizedBox(height: Space.xs),
          Row(
            children: [
              for (final d in const ['א', 'ב', 'ג', 'ד', 'ה', 'ו', 'ש'])
                Expanded(
                  child: Text(d, textAlign: TextAlign.center, style: AppText.caption.copyWith(color: c.textSecondary)),
                ),
            ],
          ),
          const SizedBox(height: Space.xs),
          for (var row = 0; row < lead + days; row += 7) Row(children: [for (var i = row; i < row + 7; i++) Expanded(child: cell(i))]),
        ],
      ),
    );
  }
}

/// A field of the computer's forms that opens a picker under itself: its value and what kind of picker it is.
class AppPopoverField extends StatelessWidget {
  const AppPopoverField({super.key, required this.text, required this.semanticLabel, required this.panel, this.width, this.enabled = true, this.icon, this.error = false});

  final String text;
  final String semanticLabel;
  final Widget Function(BuildContext context, VoidCallback close) panel;

  /// Null fills its place.
  final double? width;
  final bool enabled;

  /// At the end; a chevron when null.
  final AppGlyph? icon;
  final bool error;

  @override
  Widget build(BuildContext context) => AppPopover(
    panel: panel,
    builder: (context, toggle, open) {
      final c = context.colors;
      return Pressable(
        onTap: enabled ? toggle : null,
        borderRadius: Radii.inner,
        semanticLabel: semanticLabel,
        builder: (_, _) => Container(
          width: width,
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          decoration: BoxDecoration(
            color: enabled ? c.bgSurface : c.bgSubtle,
            borderRadius: Radii.circular(Radii.inner),
            border: Border.all(
              color: error
                  ? c.borderDanger
                  : open
                  ? c.borderFocus
                  : c.borderDefault,
              width: open || error ? Strokes.thick : Strokes.thin,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyMedium.copyWith(color: enabled ? c.textPrimary : c.textDisabled)),
              ),
              AppGlyphIcon(icon ?? AppIcons.chevronDown, size: 18, color: enabled ? c.iconSecondary : c.iconDisabled),
            ],
          ),
        ),
      );
    },
  );
}
