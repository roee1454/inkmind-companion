import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_avatar.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
import 'app_menu.dart';
import 'pressable.dart';

/// One block in a [TimeGrid] column. Times are minutes from midnight.
class TimeGridEvent {
  const TimeGridEvent({
    required this.start,
    required this.end,
    required this.title,
    this.subtitle,
    this.colorKey,
    this.tentative = false,
    this.blocked = false,
    this.warning = false,
    this.tooltip,
    this.onTap,
    this.onMove,
    this.menu = const [],
  });

  final int start;
  final int end;
  final String title;
  final String? subtitle;

  /// The person the block belongs to (an artist id): same key, same colour, as in [personColors].
  final String? colorKey;

  /// Not confirmed yet: drawn with a dashed outline on the surface colour.
  final bool tentative;

  /// Time held without a customer (a time block): grey, no colour.
  final bool blocked;

  /// The block is about someone staff were warned about (a blacklisted customer): a warning sign before the title.
  final bool warning;

  /// Shown on hover with a mouse; defaults to the title and subtitle.
  final String? tooltip;
  final VoidCallback? onTap;

  /// Set when the block can be dragged with the mouse to another time or column: called once on drop with the column it
  /// landed in and its new start (snapped to [TimeGrid.snapMinutes]). The caller confirms before changing anything.
  final void Function(int column, int start)? onMove;

  /// A right click opens these (see [AppContextMenu]).
  final List<AppMenuEntry> menu;
}

/// One column of a [TimeGrid], usually a day.
class TimeGridColumn {
  const TimeGridColumn({
    required this.title,
    required this.subtitle,
    this.events = const [],
    this.highlighted = false,
    this.closedLabel,
    this.badge,
    this.onHeaderTap,
    this.onEmptyTap,
  });

  /// "ראשון".
  final String title;

  /// "21.12".
  final String subtitle;
  final List<TimeGridEvent> events;

  /// Today: the date gets the brand circle.
  final bool highlighted;

  /// The column is shaded and shows this label (closed day).
  final String? closedLabel;

  /// Small count next to the header ("3").
  final String? badge;
  final VoidCallback? onHeaderTap;

  /// Tap on empty time in the column.
  final VoidCallback? onEmptyTap;
}

/// A week (or any set of columns) laid out on an hour grid, for wide screens: an hour gutter at the start edge, a header per
/// column, blocks placed by time and split into lanes where they overlap, and a line at the current time. The hour rows
/// stretch to fill the height they get, and scroll when there is not enough of it.
class TimeGrid extends StatefulWidget {
  const TimeGrid({
    super.key,
    required this.columns,
    this.startHour = 9,
    this.endHour = 21,
    this.minHourHeight = 52,
    this.now,
  });

  final List<TimeGridColumn> columns;
  final int startHour;
  final int endHour;
  final double minHourHeight;

  /// Column index and minute of the current time, when it falls in the grid. A negative column draws it across every
  /// column (one day split by person).
  final ({int column, int minutes})? now;

  static const double gutter = 56;
  static const double headerHeight = 60;

  /// A dragged block moves in steps of this many minutes.
  static const int snapMinutes = 15;

  @override
  State<TimeGrid> createState() => _TimeGridState();
}

/// A block being dragged: where it came from, where it would land.
class _Drag {
  _Drag(this.event, this.from, this.grab) : column = from, start = event.start;
  final TimeGridEvent event;
  final int from;

  /// Minutes between the block's start and the point it was picked up at.
  final int grab;
  int column;
  int start;
}

class _TimeGridState extends State<TimeGrid> {
  final _scroll = ScrollController();
  final _columnKeys = <GlobalKey>[];
  double _hourHeight = 52;
  _Drag? _drag;

  /// The column under a point on screen, and the minute of day at its height.
  (int, int)? _hit(Offset global) {
    for (var i = 0; i < _columnKeys.length; i++) {
      final box = _columnKeys[i].currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) continue;
      final local = box.globalToLocal(global);
      if (local.dx >= 0 && local.dx <= box.size.width) {
        return (i, widget.startHour * 60 + (local.dy / _hourHeight * 60).round());
      }
    }
    return null;
  }

  void _dragStart(TimeGridEvent e, int column, Offset global) {
    final hit = _hit(global);
    setState(() => _drag = _Drag(e, column, hit == null ? 0 : hit.$2 - e.start));
  }

  void _dragUpdate(Offset global) {
    final d = _drag, hit = _hit(global);
    if (d == null || hit == null) return;
    final length = d.event.end - d.event.start;
    const step = TimeGrid.snapMinutes;
    final top = widget.startHour * 60, bottom = widget.endHour * 60;
    final start = (((hit.$2 - d.grab) / step).round() * step).clamp(top, math.max(top, bottom - length)).toInt();
    // A closed column (a closed day, an artist who is off) takes nothing.
    final column = widget.columns[hit.$1].closedLabel == null ? hit.$1 : d.column;
    if (column != d.column || start != d.start) {
      setState(() {
        d.column = column;
        d.start = start;
      });
    }
  }

  void _dragEnd() {
    final d = _drag;
    setState(() => _drag = null);
    if (d == null || (d.column == d.from && d.start == d.event.start)) return;
    d.event.onMove?.call(d.column, d.start);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hours = math.max(1, widget.endHour - widget.startHour);
    return Container(
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.md),
        border: Border.all(color: c.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: TimeGrid.headerHeight,
            child: Row(
              children: [
                const SizedBox(width: TimeGrid.gutter),
                for (final col in widget.columns) Expanded(child: _Header(col)),
              ],
            ),
          ),
          Container(height: 1, color: c.borderDefault),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final hourHeight = math.max(widget.minHourHeight, box.maxHeight / hours);
                _hourHeight = hourHeight;
                while (_columnKeys.length < widget.columns.length) {
                  _columnKeys.add(GlobalKey());
                }
                final height = hourHeight * hours;
                return Scrollbar(
                  controller: _scroll,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: SizedBox(
                      height: height,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: TimeGrid.gutter,
                            child: _Gutter(startHour: widget.startHour, hours: hours, hourHeight: hourHeight),
                          ),
                          for (var i = 0; i < widget.columns.length; i++)
                            Expanded(
                              child: _DayColumn(
                                key: _columnKeys[i],
                                column: widget.columns[i],
                                drag: _drag,
                                onDragStart: (e, global) => _dragStart(e, i, global),
                                onDragUpdate: _dragUpdate,
                                onDragEnd: _dragEnd,
                                ghost: _drag != null && _drag!.column == i ? _drag : null,
                                startHour: widget.startHour,
                                hours: hours,
                                hourHeight: hourHeight,
                                nowMinutes: widget.now != null && (widget.now!.column == i || widget.now!.column < 0) ? widget.now!.minutes : null,
                                // Across every column the line has one dot, at the start.
                                nowDot: widget.now?.column == i || i == 0,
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
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.col);
  final TimeGridColumn col;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final closed = col.closedLabel != null;
    final date = Container(
      constraints: const BoxConstraints(minWidth: 28),
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: col.highlighted ? c.actionPrimary : null,
        borderRadius: Radii.circular(Radii.full),
      ),
      child: Text(
        col.subtitle,
        style: AppText.labelLarge.copyWith(
          color: col.highlighted ? c.textOnPrimary : closed ? c.textTertiary : c.textPrimary,
        ),
      ),
    );
    final content = Container(
      decoration: BoxDecoration(
        color: closed ? c.bgSubtle : null,
        border: BorderDirectional(start: BorderSide(color: c.borderDefault)),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
      // A narrow column stacks the day over the date; anything still too wide shrinks rather than overflows.
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 120;
          final parts = [
            Text(col.title, style: AppText.labelMedium.copyWith(color: closed ? c.textTertiary : c.textSecondary)),
            if (wide) const SizedBox(width: Space.sm),
            date,
            if (wide && col.badge != null) ...[
              const SizedBox(width: Space.xs),
              Text(col.badge!, style: AppText.caption.copyWith(color: c.textTertiary)),
            ],
          ];
          return FittedBox(
            fit: BoxFit.scaleDown,
            child: wide
                ? Row(mainAxisSize: MainAxisSize.min, children: parts)
                : Column(mainAxisSize: MainAxisSize.min, children: parts),
          );
        },
      ),
    );
    if (col.onHeaderTap == null) return content;
    return Pressable(
      onTap: col.onHeaderTap,
      borderRadius: 0,
      motion: PressMotion.none,
      semanticLabel: '${col.title} ${col.subtitle}',
      builder: (context, _) => content,
    );
  }
}

class _Gutter extends StatelessWidget {
  const _Gutter({required this.startHour, required this.hours, required this.hourHeight});
  final int startHour;
  final int hours;
  final double hourHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      children: [
        for (var h = 1; h < hours; h++)
          PositionedDirectional(
            top: h * hourHeight - 8,
            start: 0,
            end: Space.sm,
            child: Text(
              '${(startHour + h).toString().padLeft(2, '0')}:00',
              textAlign: TextAlign.end,
              style: AppText.caption.copyWith(color: c.textTertiary, height: 1.2),
            ),
          ),
      ],
    );
  }
}

/// A placed event: its lane and how many lanes its overlap group has.
class LanePlacement {
  LanePlacement(this.e);
  final TimeGridEvent e;
  int lane = 0;
  int lanes = 1;
}

/// Splits overlapping events into side-by-side lanes. Events that touch end to start do not overlap.
List<LanePlacement> layoutLanes(List<TimeGridEvent> events) {
  final sorted = [...events]..sort((a, b) => a.start != b.start ? a.start.compareTo(b.start) : b.end.compareTo(a.end));
  final out = <LanePlacement>[];
  var group = <LanePlacement>[];
  var laneEnds = <int>[];
  var groupEnd = -1;
  void close() {
    for (final p in group) {
      p.lanes = laneEnds.length;
    }
    group = [];
    laneEnds = [];
  }

  for (final e in sorted) {
    if (group.isNotEmpty && e.start >= groupEnd) close();
    final p = LanePlacement(e);
    var lane = laneEnds.indexWhere((end) => end <= e.start);
    if (lane == -1) {
      lane = laneEnds.length;
      laneEnds.add(e.end);
    } else {
      laneEnds[lane] = e.end;
    }
    p.lane = lane;
    group.add(p);
    out.add(p);
    groupEnd = group.length == 1 ? e.end : math.max(groupEnd, e.end);
  }
  close();
  return out;
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({
    super.key,
    required this.column,
    this.drag,
    this.ghost,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
    required this.startHour,
    required this.hours,
    required this.hourHeight,
    this.nowMinutes,
    this.nowDot = true,
  });

  final TimeGridColumn column;
  final bool nowDot;

  /// The block being dragged anywhere in the grid (drawn faded where it was), and the drag when it would land here.
  final _Drag? drag;
  final _Drag? ghost;
  final void Function(TimeGridEvent e, Offset global)? onDragStart;
  final ValueChanged<Offset>? onDragUpdate;
  final VoidCallback? onDragEnd;
  final int startHour;
  final int hours;
  final double hourHeight;
  final int? nowMinutes;

  double _y(int minutes) => (minutes - startHour * 60) / 60 * hourHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final closed = column.closedLabel != null;
    final top = startHour * 60, bottom = (startHour + hours) * 60;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final placed = layoutLanes([
          for (final e in column.events)
            if (e.end > top && e.start < bottom) e,
        ]);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: closed ? c.bgSubtle : null,
            border: BorderDirectional(start: BorderSide(color: c.borderDefault)),
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: closed ? null : column.onEmptyTap,
                  child: CustomPaint(painter: _HourLines(hours: hours, hourHeight: hourHeight, color: c.borderDefault)),
                ),
              ),
              if (closed)
                PositionedDirectional(
                  top: Space.md,
                  start: 0,
                  end: 0,
                  child: Text(
                    column.closedLabel!,
                    textAlign: TextAlign.center,
                    style: AppText.labelSmall.copyWith(color: c.textTertiary),
                  ),
                ),
              for (final p in placed)
                PositionedDirectional(
                  top: _y(math.max(p.e.start, top)) + 1,
                  height: math.max(18, _y(math.min(p.e.end, bottom)) - _y(math.max(p.e.start, top)) - 2),
                  start: 3 + (w - 6) / p.lanes * p.lane,
                  width: (w - 6) / p.lanes - (p.lanes > 1 ? 2 : 0),
                  child: _movable(p.e, AppContextMenu(entries: p.e.menu, child: Opacity(opacity: identical(drag?.event, p.e) ? 0.35 : 1, child: _EventBlock(p.e)))),
                ),
              if (ghost != null)
                PositionedDirectional(
                  top: _y(ghost!.start) + 1,
                  height: math.max(18, _y(ghost!.start + ghost!.event.end - ghost!.event.start) - _y(ghost!.start) - 2),
                  start: 3,
                  end: 3,
                  child: IgnorePointer(child: _Ghost(ghost!)),
                ),
              if (nowMinutes != null && nowMinutes! >= top && nowMinutes! <= bottom)
                PositionedDirectional(
                  top: _y(nowMinutes!) - 4,
                  start: 0,
                  end: 0,
                  child: IgnorePointer(
                    child: SizedBox(
                      height: 8,
                      child: Stack(
                        alignment: AlignmentDirectional.centerStart,
                        children: [
                          Container(height: 2, color: c.actionSecondary),
                          if (nowDot)
                            Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(color: c.actionSecondary, shape: BoxShape.circle),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

extension on _DayColumn {
  /// A block that can move follows the mouse while dragged; the grid draws where it would land.
  Widget _movable(TimeGridEvent e, Widget child) {
    if (e.onMove == null || onDragStart == null) return child;
    return MouseRegion(
      cursor: drag == null ? SystemMouseCursors.grab : SystemMouseCursors.grabbing,
      child: GestureDetector(
        onPanStart: (d) => onDragStart!(e, d.globalPosition),
        onPanUpdate: (d) => onDragUpdate?.call(d.globalPosition),
        onPanEnd: (_) => onDragEnd?.call(),
        onPanCancel: () => onDragEnd?.call(),
        child: child,
      ),
    );
  }
}

/// Where a dragged block would land: its outline and the new time.
class _Ghost extends StatelessWidget {
  const _Ghost(this.drag);
  final _Drag drag;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    String hhmm(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
    final end = drag.start + drag.event.end - drag.event.start;
    return CustomPaint(
      foregroundPainter: TimeGridDashedBorder(color: c.actionPrimary, radius: Radii.xs),
      child: Container(
        decoration: BoxDecoration(color: c.bgAccentSubtle.withValues(alpha: 0.85), borderRadius: Radii.circular(Radii.xs)),
        padding: const EdgeInsetsDirectional.fromSTEB(6, 3, 4, 3),
        alignment: AlignmentDirectional.topStart,
        child: Text(
          '\u2066${hhmm(drag.start)}–${hhmm(end)}\u2069',
          maxLines: 1,
          style: AppText.labelSmall.copyWith(color: c.textBrand),
        ),
      ),
    );
  }
}

class _HourLines extends CustomPainter {
  _HourLines({required this.hours, required this.hourHeight, required this.color});
  final int hours;
  final double hourHeight;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final solid = Paint()
      ..color = color
      ..strokeWidth = 1;
    final half = Paint()
      ..color = color.withValues(alpha: color.a * 0.45)
      ..strokeWidth = 1;
    for (var h = 1; h < hours; h++) {
      final y = h * hourHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), solid);
    }
    for (var h = 0; h < hours; h++) {
      final y = h * hourHeight + hourHeight / 2;
      for (var x = 0.0; x < size.width; x += 6) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 3, size.width), y), half);
      }
    }
  }

  @override
  bool shouldRepaint(_HourLines old) => old.hours != hours || old.hourHeight != hourHeight || old.color != color;
}

/// A block's fill and its ink (the edge, the subtitle): its artist's colour, grey for held time, the surface with an
/// outline in the artist's colour while it waits for approval. The month grid paints its rows the same way.
(Color fill, Color ink) timeGridEventColors(BuildContext context, TimeGridEvent e) {
  final c = context.colors;
  final dark = Theme.of(context).brightness == Brightness.dark;
  final key = e.colorKey?.trim();
  final (Color tint, Color ink) = e.blocked
      ? (c.bgSubtle, c.textSecondary)
      : key == null || key.isEmpty
      ? (c.bgAccentSubtle, c.textBrand)
      : personColors(key, dark: dark);
  return (e.tentative ? c.bgSurface : tint, ink);
}

class _EventBlock extends StatelessWidget {
  const _EventBlock(this.e);
  final TimeGridEvent e;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color fill, Color ink) = timeGridEventColors(context, e);
    final tip = e.tooltip ?? [e.title, if (e.subtitle != null) e.subtitle!].join('\n');
    return Tooltip(
      message: tip,
      waitDuration: const Duration(milliseconds: 400),
      child: Pressable(
        onTap: e.onTap,
        borderRadius: Radii.xs,
        motion: PressMotion.none,
        semanticLabel: tip,
        builder: (context, _) => CustomPaint(
          foregroundPainter: e.tentative ? TimeGridDashedBorder(color: ink, radius: Radii.xs) : null,
          child: Container(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: Radii.circular(Radii.xs),
              border: e.tentative ? null : BorderDirectional(start: BorderSide(color: ink, width: 3)),
            ),
            padding: const EdgeInsetsDirectional.fromSTEB(6, 3, 4, 3),
            child: LayoutBuilder(
              builder: (context, box) {
                final roomy = box.maxHeight >= 38;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          if (e.warning)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(end: 3),
                                child: AppGlyphIcon(AppIcons.warning, size: 13, color: c.actionDanger, tintOpacity: 0),
                              ),
                            ),
                          TextSpan(text: e.title),
                        ],
                      ),
                      maxLines: roomy ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.labelSmall.copyWith(color: e.blocked ? c.textSecondary : c.textPrimary, height: 1.25),
                    ),
                    if (roomy && e.subtitle != null)
                      Flexible(
                        child: Text(
                          e.subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption.copyWith(color: ink, height: 1.25),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The dashed outline of a block that is not confirmed yet.
class TimeGridDashedBorder extends CustomPainter {
  TimeGridDashedBorder({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(0.75));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 8) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 4, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(TimeGridDashedBorder old) => old.color != color || old.radius != radius;
}
