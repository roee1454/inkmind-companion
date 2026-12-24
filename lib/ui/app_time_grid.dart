import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_avatar.dart';
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
import 'app_menu.dart';
import 'pressable.dart';

/// "09:05" for a minute of the day.
String timeGridTime(int minutes) => '${(minutes ~/ 60 % 24).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

/// One block of the computer's calendar: in a [TimeGrid] column, a [WeekBoard] cell or a [MonthGrid] day. Times are minutes
/// from midnight.
class TimeGridEvent {
  const TimeGridEvent({
    required this.start,
    required this.end,
    required this.title,
    this.subtitle,
    this.colorKey,
    this.tentative = false,
    this.blocked = false,
    this.off = false,
    this.warning = false,
    this.tooltip,
    this.onTap,
    this.onMove,
    this.onPlace,
    this.menu = const [],
  });

  final int start;
  final int end;
  final String title;

  /// What it is, under the title and the hours where there is room ("סשן 2 מתוך 3 · פרח על הכתף").
  final String? subtitle;

  /// The person the block belongs to (an artist id): same key, same colour, as in [personColors].
  final String? colorKey;

  /// Not confirmed yet: drawn with a dashed outline on the surface colour.
  final bool tentative;

  /// Time held without a customer (a time block): grey, no colour.
  final bool blocked;

  /// It will not take place (cancelled, a no-show): grey, its title struck through.
  final bool off;

  /// The block is about someone staff were warned about (a blacklisted customer): a warning sign before the title.
  final bool warning;

  /// Shown on hover with a mouse; defaults to the title, the hours and the subtitle.
  final String? tooltip;
  final VoidCallback? onTap;

  /// Set when the block can be dragged with the mouse to another time or column: called once on drop with the column it
  /// landed in and its new start (snapped to [TimeGrid.snapMinutes]). The caller confirms before changing anything.
  final void Function(int column, int start)? onMove;

  /// The same on a [WeekBoard], which has no hours: called with the row and the day it was dropped in.
  final void Function(int row, int day)? onPlace;

  /// A right click opens these (see [AppContextMenu]).
  final List<AppMenuEntry> menu;

  /// "11:20 עד 13:50".
  String get hours => '${timeGridTime(start)} עד ${timeGridTime(end)}';
}

/// One column of a [TimeGrid] (a day, or a person in a day) or a day of a [WeekBoard].
class TimeGridColumn {
  const TimeGridColumn({
    required this.title,
    required this.subtitle,
    this.events = const [],
    this.highlighted = false,
    this.initials,
    this.colorKey,
    this.closedLabel,
    this.closedDetail,
    this.slim = false,
    this.note,
    this.onHeaderTap,
    this.onEmptyTap,
  });

  /// "ראשון", or a person's name.
  final String title;

  /// "21.12", or the person's hours.
  final String subtitle;
  final List<TimeGridEvent> events;

  /// Today: the date stands on the brand colour and the column is tinted.
  final bool highlighted;

  /// Set for a person: their avatar opens the header, and [subtitle] stands under the name.
  final String? initials;
  final String? colorKey;

  /// The column is shaded, and shows this label while it has no events (a closed day, a day off).
  final String? closedLabel;

  /// A quiet line under [closedLabel].
  final String? closedDetail;

  /// A closed column with nothing in it takes only the room its header needs.
  final bool slim;

  /// How much the column holds, in the header ("3 תורים").
  final String? note;
  final VoidCallback? onHeaderTap;

  /// Tap on empty time in the column.
  final VoidCallback? onEmptyTap;

  static double slimWidth(BuildContext context) => MediaQuery.sizeOf(context).width < Breakpoints.wide ? 50 : 64;
}

/// A week (or any set of columns) laid out on an hour grid, for wide screens, on a card of its own: an hour gutter at the
/// start edge, a header per column, blocks placed by time and split into lanes where they overlap, and a line at the
/// current time. The hour rows stretch to fill the height they get, and scroll when there is not enough of it.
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

  static const double gutter = 58;
  static const double headerHeight = 62;

  /// Above the first hour's line and under the last one, so the first hour's name has room.
  static const double topPad = 12;
  static const double bottomPad = 8;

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
        return (i, widget.startHour * 60 + ((local.dy - TimeGrid.topPad) / _hourHeight * 60).round());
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
    final hours = math.max(1, widget.endHour - widget.startHour);
    Widget place(int i, Widget child) => widget.columns[i].slim ? SizedBox(width: TimeGridColumn.slimWidth(context), child: child) : Expanded(child: child);
    return AppCard.flush(
      // Nothing explains itself while a block is dragged over it.
      child: TooltipVisibility(
        visible: _drag == null,
        child: Column(
        children: [
          SizedBox(
            height: TimeGrid.headerHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(width: TimeGrid.gutter),
                for (var i = 0; i < widget.columns.length; i++) place(i, TimeGridHeader(widget.columns[i])),
              ],
            ),
          ),
          Container(height: 1, color: context.colors.borderHair),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                const pads = TimeGrid.topPad + TimeGrid.bottomPad;
                final hourHeight = math.max(widget.minHourHeight, (box.maxHeight - pads) / hours);
                _hourHeight = hourHeight;
                while (_columnKeys.length < widget.columns.length) {
                  _columnKeys.add(GlobalKey());
                }
                return Scrollbar(
                  controller: _scroll,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: SizedBox(
                      height: hourHeight * hours + pads,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: TimeGrid.gutter,
                            child: _Gutter(startHour: widget.startHour, hours: hours, hourHeight: hourHeight),
                          ),
                          for (var i = 0; i < widget.columns.length; i++)
                            place(
                              i,
                              _DayColumn(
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
      ),
    );
  }
}

/// The head of a column: a day with its date and how much it holds under it, or a person with their hours.
class TimeGridHeader extends StatelessWidget {
  const TimeGridHeader(this.col, {super.key});
  final TimeGridColumn col;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final empty = col.closedLabel != null && col.events.isEmpty;
    final person = col.initials != null;
    final note = col.note == null ? null : Text(col.note!, maxLines: 1, style: context.meta.copyWith(color: c.textTertiary));
    final Widget content;
    if (person) {
      content = LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            // Many people in a small window: the name and the hours come before the picture.
            if (col.initials!.isNotEmpty && box.maxWidth >= 116) ...[AppAvatar(initials: col.initials, colorKey: col.colorKey, size: AvatarSize.small), SizedBox(width: box.maxWidth < 150 ? 6 : 10)],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(col.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(fontSize: 15, color: c.textPrimary)),
                  if (col.subtitle.isNotEmpty)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(col.subtitle, maxLines: 1, style: context.meta.copyWith(color: c.textTertiary)),
                    ),
                ],
              ),
            ),
            if (note != null && box.maxWidth >= 190) ...[const SizedBox(width: Space.xs), note],
          ],
        ),
      );
    } else {
      final date = Container(
        padding: EdgeInsets.symmetric(horizontal: col.highlighted ? 9 : 0),
        decoration: BoxDecoration(color: col.highlighted ? c.actionPrimary : null, borderRadius: Radii.circular(Radii.md)),
        child: Text(
          col.subtitle,
          style: AppText.labelLarge.copyWith(
            height: 1.5,
            color: col.highlighted
                ? c.textOnPrimary
                : empty
                ? c.textTertiary
                : c.textBrand,
          ),
        ),
      );
      final day = Text(col.title, style: AppText.bodySmall.copyWith(color: empty ? c.textTertiary : c.textSecondary));
      // Anything still too wide for the column shrinks rather than overflows.
      content = Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (col.slim) ...[day, date] else Row(mainAxisSize: MainAxisSize.min, children: [day, const SizedBox(width: 5), date]),
              ?note,
            ],
          ),
        ),
      );
    }
    final box = Container(
      decoration: BoxDecoration(
        color: empty && !person ? c.bgCanvas : null,
        border: BorderDirectional(start: BorderSide(color: c.borderHair)),
      ),
      padding: EdgeInsets.symmetric(horizontal: !person ? Space.xs : MediaQuery.sizeOf(context).width < Breakpoints.wide ? Space.sm : 14),
      child: content,
    );
    if (col.onHeaderTap == null) return box;
    return Pressable(
      onTap: col.onHeaderTap,
      borderRadius: 0,
      motion: PressMotion.none,
      semanticLabel: '${col.title} ${col.subtitle}',
      builder: (context, _) => box,
    );
  }
}

/// The words of a closed column: why, and that the studio is closed.
class TimeGridClosedWords extends StatelessWidget {
  const TimeGridClosedWords(this.col, {super.key});
  final TimeGridColumn col;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final quiet = AppText.bodySmall.copyWith(fontSize: 13, color: c.textTertiary);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.xs,
          children: [
            Text(
              col.closedLabel!,
              textAlign: TextAlign.center,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: col.closedDetail == null ? quiet : AppText.labelMedium.copyWith(color: c.textSecondary),
            ),
            if (col.closedDetail != null) Text(col.closedDetail!, textAlign: TextAlign.center, style: quiet),
          ],
        ),
      ),
    );
  }
}

/// The tint of today's column.
Color timeGridToday(AppColors c) => c.bgAccentSubtle.withValues(alpha: 0.28);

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
        for (var h = 0; h < hours; h++)
          PositionedDirectional(
            top: TimeGrid.topPad + h * hourHeight - 8,
            start: 0,
            end: 10,
            child: Text(
              timeGridTime((startHour + h) * 60),
              textAlign: TextAlign.end,
              style: context.meta.copyWith(color: c.textTertiary),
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
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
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
  final void Function(TimeGridEvent e, Offset global) onDragStart;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback onDragEnd;
  final int startHour;
  final int hours;
  final double hourHeight;
  final int? nowMinutes;

  double _y(int minutes) => TimeGrid.topPad + (minutes - startHour * 60) / 60 * hourHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final closed = column.closedLabel != null;
    final top = startHour * 60, bottom = (startHour + hours) * 60;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: closed
            ? c.bgCanvas
            : column.highlighted
            ? timeGridToday(c)
            : null,
        border: BorderDirectional(start: BorderSide(color: c.borderHair)),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth - 8;
          final placed = layoutLanes([
            for (final e in column.events)
              if (e.end > top && e.start < bottom) e,
          ]);
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: column.onEmptyTap,
                  child: closed ? null : CustomPaint(painter: _HourLines(hours: hours, hourHeight: hourHeight, color: c.borderHair)),
                ),
              ),
              if (closed && column.events.isEmpty) Positioned.fill(child: IgnorePointer(child: TimeGridClosedWords(column))),
              for (final p in placed)
                PositionedDirectional(
                  top: _y(math.max(p.e.start, top)),
                  height: math.max(22, _y(math.min(p.e.end, bottom)) - _y(math.max(p.e.start, top)) - 2),
                  start: 4 + w / p.lanes * p.lane,
                  width: w / p.lanes - (p.lanes > 1 ? 2 : 0),
                  child: TimeGridMovable(
                    enabled: p.e.onMove != null,
                    dragging: drag != null,
                    dragged: identical(drag?.event, p.e),
                    onStart: (at) => onDragStart(p.e, at),
                    onUpdate: onDragUpdate,
                    onEnd: onDragEnd,
                    child: TimeGridEventBlock(p.e),
                  ),
                ),
              if (nowMinutes != null && nowMinutes! >= top && nowMinutes! <= bottom)
                PositionedDirectional(
                  top: _y(nowMinutes!) - 5,
                  start: 0,
                  end: 0,
                  height: 10,
                  child: IgnorePointer(
                    child: Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        Container(height: 2, color: c.borderFocus),
                        if (nowDot)
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(color: c.borderFocus, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  ),
                ),
              if (ghost != null)
                PositionedDirectional(
                  top: _y(ghost!.start),
                  height: math.max(24, _y(ghost!.start + ghost!.event.end - ghost!.event.start) - _y(ghost!.start) - 2),
                  start: 4,
                  end: 4,
                  child: IgnorePointer(
                    child: TimeGridGhost(title: '${timeGridTime(ghost!.start)} עד ${timeGridTime(ghost!.start + ghost!.event.end - ghost!.event.start)}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A block that can be dragged with the mouse: it fades where it was while the grid draws where it would land.
class TimeGridMovable extends StatelessWidget {
  const TimeGridMovable({
    super.key,
    required this.enabled,
    required this.dragging,
    required this.dragged,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.child,
  });

  final bool enabled;

  /// Something is being dragged, and whether it is this one.
  final bool dragging;
  final bool dragged;

  /// The point on screen the drag is at.
  final ValueChanged<Offset> onStart;
  final ValueChanged<Offset> onUpdate;
  final VoidCallback onEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return MouseRegion(
      cursor: dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
      child: GestureDetector(
        onPanStart: (d) => onStart(d.globalPosition),
        onPanUpdate: (d) => onUpdate(d.globalPosition),
        onPanEnd: (_) => onEnd(),
        onPanCancel: onEnd,
        child: Opacity(opacity: dragged ? 0.35 : 1, child: child),
      ),
    );
  }
}

/// Where a dragged block would land: its outline, and the new time or place.
class TimeGridGhost extends StatelessWidget {
  const TimeGridGhost({super.key, required this.title, this.detail});
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      foregroundPainter: TimeGridDashedBorder(color: c.borderFocus, radius: timeGridRadius, width: 2),
      child: Container(
        decoration: BoxDecoration(color: c.bgSurface, borderRadius: Radii.circular(timeGridRadius), boxShadow: DeskShadows.card(context)),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        alignment: AlignmentDirectional.topStart,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: _titleStyle.copyWith(color: c.textLink)),
            if (detail != null) Text(detail!, maxLines: 1, overflow: TextOverflow.ellipsis, style: _lineStyle.copyWith(color: c.textLink)),
          ],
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
    final line = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var h = 0; h <= hours; h++) {
      final y = TimeGrid.topPad + h * hourHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_HourLines old) => old.hours != hours || old.hourHeight != hourHeight || old.color != color;
}

const double timeGridRadius = 9;
const double _titleLine = 17;
const double _line = 16;
final TextStyle _titleStyle = AppText.labelSmall.copyWith(fontSize: 13, height: _titleLine / 13);
final TextStyle _lineStyle = AppText.caption.copyWith(height: _line / 12, fontFeatures: const [FontFeature.tabularFigures()]);

/// A block's fill and its ink (the outline, the hours): its artist's colour, grey for held time and for what will not take
/// place, the surface with an outline in the artist's colour while it waits for approval.
(Color fill, Color ink) timeGridEventColors(BuildContext context, TimeGridEvent e) {
  final c = context.colors;
  final dark = Theme.of(context).brightness == Brightness.dark;
  final key = e.colorKey?.trim();
  final (Color tint, Color ink) = e.off
      ? (c.bgSubtle, c.textTertiary)
      : e.blocked
      ? (c.bgSubtle, c.textSecondary)
      : key == null || key.isEmpty
      ? (c.bgAccentSubtle, c.textLink)
      : personColors(key, dark: dark);
  return (e.tentative ? c.bgSurface : tint, ink);
}

/// What every drawing of an event shares: its colours, its outline while it waits, the tip on hover, the click and the
/// right click.
class _EventShell extends StatelessWidget {
  const _EventShell({required this.e, required this.radius, required this.padding, required this.builder});
  final TimeGridEvent e;
  final double radius;
  final EdgeInsets padding;
  final Widget Function(BuildContext context, Color ink) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color fill, Color ink) = timeGridEventColors(context, e);
    final tip = e.tooltip ?? [e.title, e.hours, ?e.subtitle].join('\n');
    return AppContextMenu(
      entries: e.menu,
      child: Tooltip(
        message: tip,
        waitDuration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: c.actionPrimary, borderRadius: Radii.circular(Radii.md), boxShadow: DeskShadows.float(context)),
        textStyle: AppText.bodySmall.copyWith(fontSize: 13, color: c.textOnPrimary),
        child: Pressable(
          onTap: e.onTap,
          borderRadius: radius,
          motion: PressMotion.none,
          semanticLabel: tip,
          builder: (context, _) => CustomPaint(
            foregroundPainter: e.tentative ? TimeGridDashedBorder(color: ink, radius: radius) : null,
            child: Container(
              decoration: BoxDecoration(color: fill, borderRadius: Radii.circular(radius)),
              padding: padding,
              child: builder(context, ink),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _eventTitle(BuildContext context, TimeGridEvent e, {int maxLines = 1}) {
  final c = context.colors;
  return Text.rich(
    TextSpan(
      children: [
        if (e.warning)
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: AppGlyphIcon(AppIcons.warning, size: 13, color: c.actionDanger, tintOpacity: 0),
            ),
          ),
        TextSpan(text: e.title),
      ],
    ),
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: _titleStyle.copyWith(
      color: e.off
          ? c.textTertiary
          : e.blocked
          ? c.textSecondary
          : c.textPrimary,
      decoration: e.off ? TextDecoration.lineThrough : null,
    ),
  );
}

/// An event on one line: its start and its title. For a day of the [MonthGrid] and a full cell of the [WeekBoard].
class TimeGridEventLine extends StatelessWidget {
  const TimeGridEventLine(this.e, {super.key});
  final TimeGridEvent e;

  static const double height = 22;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: _EventShell(
      e: e,
      radius: Radii.sm,
      padding: const EdgeInsets.symmetric(horizontal: Space.sm),
      // A narrow day (a small window) keeps the title and drops the time; the tooltip still has both.
      builder: (context, ink) => LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            if (box.maxWidth >= 92) ...[Text(timeGridTime(e.start), style: _lineStyle.copyWith(color: ink)), const SizedBox(width: 6)],
            Expanded(child: _eventTitle(context, e)),
          ],
        ),
      ),
    ),
  );
}

/// An event as a block: its title, its hours, then what it is and that it waits for approval, as far as the height goes.
class TimeGridEventBlock extends StatelessWidget {
  const TimeGridEventBlock(this.e, {super.key});
  final TimeGridEvent e;

  /// The height that holds the title and the hours.
  static const double twoLines = _titleLine + _line + 8;

  @override
  Widget build(BuildContext context) => _EventShell(
    e: e,
    radius: timeGridRadius,
    padding: const EdgeInsets.symmetric(horizontal: 9),
    builder: (context, ink) => LayoutBuilder(
      builder: (context, box) {
        final scaler = MediaQuery.textScalerOf(context);
        final grow = scaler.scale(13) / 13;
        final titleLine = _titleLine * grow, line = _line * grow;
        final small = _lineStyle.copyWith(color: ink);
        final roomy = box.maxWidth >= 88;
        if (box.maxHeight < titleLine + line) {
          return Row(
            children: [
              if (roomy) ...[Text(timeGridTime(e.start), style: small), const SizedBox(width: 6)],
              Expanded(child: _eventTitle(context, e)),
            ],
          );
        }
        final pad = math.min(5.0, (box.maxHeight - titleLine - line) / 2);
        var room = box.maxHeight - pad * 2 - titleLine - line;
        // A long name takes a second line before anything under the hours does.
        final second = room >= titleLine && _wraps(context, box.maxWidth - (e.warning ? 17 : 0), scaler);
        if (second) room -= titleLine;
        final waits = e.tentative && room >= (e.subtitle == null ? line : line * 2);
        final lines = e.subtitle == null ? 0 : math.min(2, ((room - (waits ? line : 0)) / line).floor());
        return Padding(
          padding: EdgeInsets.symmetric(vertical: pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _eventTitle(context, e, maxLines: second ? 2 : 1),
              Text(roomy ? e.hours : timeGridTime(e.start), maxLines: 1, style: small),
              if (lines > 0) Text(e.subtitle!, maxLines: lines, overflow: TextOverflow.ellipsis, style: small),
              if (waits) Text('ממתין לאישור', maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
            ],
          ),
        );
      },
    ),
  );

  bool _wraps(BuildContext context, double width, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: e.title, style: DefaultTextStyle.of(context).style.merge(_titleStyle)),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout(maxWidth: math.max(0, width));
    final wraps = painter.didExceedMaxLines;
    painter.dispose();
    return wraps;
  }
}

/// The dashed outline of a block that is not confirmed yet.
class TimeGridDashedBorder extends CustomPainter {
  TimeGridDashedBorder({required this.color, required this.radius, this.width = 1.5});
  final Color color;
  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(width / 2));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 4, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(TimeGridDashedBorder old) => old.color != color || old.radius != radius || old.width != width;
}
