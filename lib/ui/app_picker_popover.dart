import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_button.dart' show AppIconButton;
import 'app_desk.dart';
import 'app_icons.dart';
import 'app_menu.dart' show floatingMenuStyle;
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
    return MenuAnchor(
      controller: _menu,
      alignmentOffset: const Offset(0, _gap),
      style: floatingMenuStyle(context, padding: 14),
      menuChildren: [DeskScope.card(context, child: Builder(builder: (context) => widget.panel(context, _menu.close)))],
      builder: (context, controller, _) => widget.builder(context, _toggle, controller.isOpen),
    );
  }
}

/// One day of the grid.
class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.semanticLabel, required this.onTap, this.selected = false, this.ringed = false, this.marked = false});

  static const double extent = 36;

  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;
  final bool selected;

  /// Today, in a month.
  final bool ringed;

  /// Where the arrow keys stand.
  final bool marked;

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
            border: marked
                ? Border.all(color: c.borderFocus, width: Strokes.thick)
                : ringed && !selected
                ? Border.all(color: c.borderStrong)
                : null,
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

/// One month as a calendar page: a press picks the day. The computer's way to pick a date. With the keyboard the arrows
/// walk over the days, Page Up and Page Down over the months, and Enter picks.
class AppDateGrid extends StatefulWidget {
  const AppDateGrid({super.key, required this.value, required this.onChanged, this.first, this.last, this.opensAt});

  /// Null while no day is chosen.
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  /// The days that can be picked; null for no limit on that side.
  final DateTime? first;
  final DateTime? last;

  /// A day of the month it opens on; the chosen one, or today, when null.
  final DateTime? opensAt;

  static const double width = 292;

  @override
  State<AppDateGrid> createState() => _AppDateGridState();
}

class _AppDateGridState extends State<AppDateGrid> {
  late DateTime _month = _monthOf(widget.opensAt ?? widget.value ?? DateTime.now());

  static DateTime _monthOf(DateTime day) => DateTime(day.year, day.month);

  @override
  void didUpdateWidget(AppDateGrid old) {
    super.didUpdateWidget(old);
    final value = widget.value;
    if (value != null && !DateUtils.isSameDay(old.value, value)) _month = _monthOf(value);
  }

  /// [day] in [month], or that month's last day when it is shorter.
  static DateTime _sameDayIn(DateTime month, int day) {
    final last = DateUtils.getDaysInMonth(month.year, month.month);
    return DateTime(month.year, month.month, day < last ? day : last);
  }

  /// The day the arrow keys stand on, once one was pressed.
  DateTime? _mark;

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    // From the marked day or the chosen one, unless the month on show was turned away from it.
    final at = [_mark, widget.value].nonNulls.where((d) => _monthOf(d) == _month).firstOrNull ?? _month;
    if (event.logicalKey == LogicalKeyboardKey.enter || event.logicalKey == LogicalKeyboardKey.space) {
      if (_mark == null || at != _mark || !_may(at)) return KeyEventResult.ignored;
      widget.onChanged(at);
      return KeyEventResult.handled;
    }
    final next = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => DateTime(at.year, at.month, at.day + next),
      LogicalKeyboardKey.arrowLeft => DateTime(at.year, at.month, at.day - next),
      LogicalKeyboardKey.arrowDown => DateTime(at.year, at.month, at.day + 7),
      LogicalKeyboardKey.arrowUp => DateTime(at.year, at.month, at.day - 7),
      LogicalKeyboardKey.pageDown => _sameDayIn(DateTime(at.year, at.month + 1), at.day),
      LogicalKeyboardKey.pageUp => _sameDayIn(DateTime(at.year, at.month - 1), at.day),
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    if (_may(to)) {
      setState(() {
        _mark = to;
        _month = _monthOf(to);
      });
    }
    return KeyEventResult.handled;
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
        marked: DateUtils.isSameDay(day, _mark),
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
                  child: Text(d, textAlign: TextAlign.center, style: context.meta.copyWith(color: c.textSecondary)),
                ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Focus(
            autofocus: true,
            onKeyEvent: _key,
            // One stop of the Tab key, not thirty-one.
            child: ExcludeFocus(
              child: Column(
                children: [
                  for (var row = 0; row < lead + days; row += 7) Row(children: [for (var i = row; i < row + 7; i++) Expanded(child: cell(i))]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
