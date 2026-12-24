import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_avatar.dart';
import 'app_desk.dart';
import 'app_time_grid.dart';
import 'pressable.dart';

/// One person of a [WeekBoard], with a cell for each of its days.
class WeekBoardRow {
  const WeekBoardRow({required this.name, required this.initials, this.colorKey, required this.cells});

  final String name;

  /// Empty for a row that is nobody's ("ללא אמן"): it has no avatar.
  final String initials;
  final String? colorKey;
  final List<WeekBoardCell> cells;
}

/// One person's day.
class WeekBoardCell {
  const WeekBoardCell({this.events = const [], this.offLabel, this.onTap});

  /// In the order they happen.
  final List<TimeGridEvent> events;

  /// The person does not work that day: a cell with no events is shaded and says this.
  final String? offLabel;

  /// A click on the cell outside its events.
  final VoidCallback? onTap;
}

/// The week of several people on a computer, on a card of its own: a row for each person and a column for each day, so
/// what happens at the same hour never shares a width and every name can be read. A cell shows its events with their hours,
/// on one line each once a row has more than fit, and "עוד N" for the rest, which opens the day. A block can be dragged to
/// another person or another day. A closed day is one shaded column.
///
/// The rows share the height and scroll once they would be lower than [minRowHeight].
class WeekBoard extends StatefulWidget {
  const WeekBoard({super.key, required this.days, required this.rows, this.legend, this.minRowHeight = 107});

  /// The heads of the seven columns; the events are in the [rows].
  final List<TimeGridColumn> days;
  final List<WeekBoardRow> rows;

  /// What the dashed outline means, in the corner.
  final String? legend;
  final double minRowHeight;

  static double personWidth(BuildContext context) => MediaQuery.sizeOf(context).width < Breakpoints.wide ? 104 : 132;

  @override
  State<WeekBoard> createState() => _WeekBoardState();
}

class _WeekBoardState extends State<WeekBoard> {
  final _scroll = ScrollController();
  final _keys = <GlobalKey>[];
  double _rowHeight = 107;
  ({TimeGridEvent event, int row, int day})? _from;
  (int row, int day)? _over;

  static const double _padV = 5, _gap = 4, _lineGap = 3;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _empty(int day) => widget.rows.every((r) => r.cells[day].events.isEmpty);

  void _update(Offset global) {
    for (var d = 0; d < widget.days.length; d++) {
      final box = _keys[d].currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      final at = box.globalToLocal(global);
      if (at.dx < 0 || at.dx > box.size.width) continue;
      // A closed day takes nothing.
      if (widget.days[d].closedLabel != null) return;
      final over = ((at.dy / _rowHeight).floor().clamp(0, widget.rows.length - 1), d);
      if (over != _over) setState(() => _over = over);
      return;
    }
  }

  void _drop() {
    final from = _from, over = _over;
    setState(() => _from = _over = null);
    if (from == null || over == null || (over.$1 == from.row && over.$2 == from.day)) return;
    from.event.onPlace?.call(over.$1, over.$2);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    while (_keys.length < widget.days.length) {
      _keys.add(GlobalKey());
    }
    Widget place(int d, Widget child) => widget.days[d].slim ? SizedBox(width: TimeGridColumn.slimWidth(context), child: child) : Expanded(child: child);
    final people = WeekBoard.personWidth(context);
    final count = math.max(1, widget.rows.length);
    return AppCard.flush(
      // Nothing explains itself while a block is dragged over it.
      child: TooltipVisibility(
        visible: _from == null,
        child: Column(
        children: [
          SizedBox(
            height: TimeGrid.headerHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: people, child: widget.legend == null ? null : _Legend(widget.legend!)),
                for (var d = 0; d < widget.days.length; d++) place(d, TimeGridHeader(widget.days[d])),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final height = _rowHeight = math.max(widget.minRowHeight, box.maxHeight / count);
                final two = ((height - _padV * 2 + _gap) / (TimeGridEventBlock.twoLines + _gap)).floor();
                final dense = [for (final r in widget.rows) r.cells.any((cell) => cell.events.length > two)];
                return Scrollbar(
                  controller: _scroll,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: SizedBox(
                      height: height * count,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: people,
                            child: Column(children: [for (final r in widget.rows) SizedBox(height: height, child: _Person(r))]),
                          ),
                          for (var d = 0; d < widget.days.length; d++)
                            place(
                              d,
                              KeyedSubtree(
                                key: _keys[d],
                                child: widget.days[d].closedLabel != null && _empty(d)
                                    ? DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: c.bgCanvas,
                                          border: BorderDirectional(top: BorderSide(color: c.borderHair), start: BorderSide(color: c.borderHair)),
                                        ),
                                        child: TimeGridClosedWords(widget.days[d]),
                                      )
                                    : Column(
                                        children: [
                                          for (var r = 0; r < widget.rows.length; r++) SizedBox(height: height, child: _cell(context, r, d, height, dense[r])),
                                        ],
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _cell(BuildContext context, int r, int d, double height, bool dense) {
    final c = context.colors;
    final day = widget.days[d], row = widget.rows[r], cell = row.cells[d];
    final events = cell.events;
    final off = cell.offLabel != null && events.isEmpty;
    final target = _from != null && _over == (r, d) && _over != (_from!.row, _from!.day);
    final gap = dense ? _lineGap : _gap;
    final size = dense ? TimeGridEventLine.height : TimeGridEventBlock.twoLines;
    final room = ((height - _padV * 2 + gap) / (size + gap)).floor();
    final shown = events.length <= room ? events.length : math.max(0, room - 1);
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: cell.onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: target
                  ? c.bgAccentSubtle
                  : off || day.closedLabel != null
                  ? c.bgCanvas
                  : day.highlighted
                  ? timeGridToday(c)
                  : null,
              border: BorderDirectional(top: BorderSide(color: c.borderHair), start: BorderSide(color: c.borderHair)),
            ),
            child: off
                ? Center(
                    child: Text(cell.offLabel!, textAlign: TextAlign.center, style: AppText.bodySmall.copyWith(fontSize: 13, color: c.textTertiary)),
                  )
                : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: _padV),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [
              for (final e in events.take(shown))
                SizedBox(
                  height: size,
                  child: TimeGridMovable(
                    enabled: e.onPlace != null,
                    dragging: _from != null,
                    dragged: identical(_from?.event, e),
                    onStart: (_) => setState(() {
                      _from = (event: e, row: r, day: d);
                      _over = (r, d);
                    }),
                    onUpdate: _update,
                    onEnd: _drop,
                    child: dense ? TimeGridEventLine(e) : TimeGridEventBlock(e),
                  ),
                ),
              if (shown < events.length) TimeGridMore(count: events.length - shown, onTap: day.onHeaderTap),
            ],
          ),
        ),
        if (target)
          PositionedDirectional(
            start: 6,
            end: 6,
            bottom: 6,
            height: TimeGridEventBlock.twoLines,
            child: IgnorePointer(child: TimeGridGhost(title: _from!.event.title, detail: '${day.title} ${day.subtitle} · ${row.name}')),
          ),
      ],
    );
  }
}

/// "עוד 2" under the events that fit.
class TimeGridMore extends StatelessWidget {
  const TimeGridMore({super.key, required this.count, required this.onTap});
  final int count;
  final VoidCallback? onTap;

  static const double height = 18;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Pressable(
      onTap: onTap,
      borderRadius: Radii.xs,
      motion: PressMotion.none,
      semanticLabel: 'עוד $count',
      builder: (_, _) => Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        child: Text('עוד $count', maxLines: 1, style: AppText.labelSmall.copyWith(height: height / 12, color: context.colors.textLink)),
      ),
    ),
  );
}

class _Person extends StatelessWidget {
  const _Person(this.row);
  final WeekBoardRow row;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final narrow = MediaQuery.sizeOf(context).width < Breakpoints.wide;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 10 : 16),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
      child: Row(
        children: [
          if (row.initials.isNotEmpty) ...[
            AppAvatar(initials: row.initials, colorKey: row.colorKey, size: narrow ? AvatarSize.small : AvatarSize.medium),
            SizedBox(width: narrow ? 8 : 10),
          ],
          Expanded(
            child: Tooltip(
              message: row.name,
              waitDuration: const Duration(milliseconds: 500),
              child: Text(row.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(fontSize: 15, color: c.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final narrow = MediaQuery.sizeOf(context).width < Breakpoints.wide;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: narrow ? 10 : 16, end: Space.xs),
      child: Row(
        children: [
          if (!narrow) ...[
            CustomPaint(
              foregroundPainter: TimeGridDashedBorder(color: c.textTertiary, radius: 4),
              size: const Size(16, 12),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(text, style: context.meta.copyWith(color: c.textTertiary))),
        ],
      ),
    );
  }
}
