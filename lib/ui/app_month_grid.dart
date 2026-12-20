import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_menu.dart';
import 'app_time_grid.dart';
import 'pressable.dart';

/// One day of a [MonthGrid].
class MonthGridDay {
  const MonthGridDay({required this.date, this.events = const [], this.inMonth = true, this.today = false, this.closedLabel, this.onTap});

  final DateTime date;

  /// The day's appointments and held time, in the order they happen. Each row shows its start time and title.
  final List<TimeGridEvent> events;

  /// A day of the month before or after, filling the first or last week: its date is quieter.
  final bool inMonth;

  /// The date gets the brand circle, as in the [TimeGrid] header.
  final bool today;

  /// The day is shaded and says this (closed: Saturday, a holiday).
  final String? closedLabel;

  /// A click on the day itself, outside its rows; also the "more" link of a day with more rows than fit.
  final VoidCallback? onTap;
}

/// A month on a computer, in the same frame as the [TimeGrid] of the week and the day: the days of the week across the
/// top (Sunday at the start edge), a row per week filling the height, and in each day its appointments as one-line rows
/// in the artist's colour (outlined while they wait for approval). A day with more than fit shows as many as it can and
/// "+N נוספים". Rows grow with the window and scroll once they would be shorter than [minWeekHeight].
class MonthGrid extends StatelessWidget {
  const MonthGrid({super.key, required this.weekdays, required this.days, this.minWeekHeight = 92});

  /// The seven column names, Sunday first.
  final List<String> weekdays;

  /// Whole weeks, Sunday to Saturday.
  final List<MonthGridDay> days;
  final double minWeekHeight;

  static const double headerHeight = 44;
  static const double rowHeight = 22;
  static const double rowGap = 2;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final weeks = (days.length / 7).ceil();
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
            height: headerHeight,
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: i == 0 ? null : BorderDirectional(start: BorderSide(color: c.borderDefault)),
                      ),
                      child: Text(weekdays[i], style: AppText.labelMedium.copyWith(color: c.textSecondary)),
                    ),
                  ),
              ],
            ),
          ),
          Container(height: 1, color: c.borderDefault),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final height = math.max(minWeekHeight, (box.maxHeight - (weeks - 1)) / weeks);
                final grid = Column(
                  children: [
                    for (var w = 0; w < weeks; w++) ...[
                      if (w > 0) Container(height: 1, color: c.borderDefault),
                      SizedBox(
                        height: height,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < 7; i++)
                              if (w * 7 + i < days.length)
                                Expanded(
                                  child: _Day(day: days[w * 7 + i], first: i == 0),
                                )
                              else
                                const Spacer(),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
                if (height * weeks + weeks - 1 <= box.maxHeight + 0.5) return grid;
                return SingleChildScrollView(child: grid);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.first});
  final MonthGridDay day;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final closed = day.closedLabel != null;
    final quiet = !day.inMonth || closed;
    final date = Container(
      constraints: const BoxConstraints(minWidth: 26),
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: day.today ? c.actionPrimary : null, borderRadius: Radii.circular(Radii.full)),
      child: Text(
        // The first of a month names it, so a grid that starts in one month and ends in the next reads by itself.
        day.date.day == 1 ? '1.${day.date.month}' : '${day.date.day}',
        style: AppText.labelMedium.copyWith(
          color: day.today
              ? c.textOnPrimary
              : quiet
              ? c.textTertiary
              : c.textPrimary,
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: closed
            ? c.bgSubtle
            : !day.inMonth
            ? c.bgCanvas
            : null,
        border: first ? null : BorderDirectional(start: BorderSide(color: c.borderDefault)),
      ),
      child: Stack(
        children: [
          // The day itself, under its rows: a click on empty space opens it.
          Positioned.fill(
            child: Pressable(
              onTap: day.onTap,
              borderRadius: 0,
              motion: PressMotion.none,
              semanticLabel: '${day.date.day}.${day.date.month}${closed ? ', ${day.closedLabel}' : ''}${day.events.isEmpty ? '' : ', ${day.events.length}'}',
              builder: (_, _) => const SizedBox.expand(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xs, Space.xs, Space.xs, Space.xs),
            child: LayoutBuilder(
              builder: (context, box) {
                const top = 26 + Space.xs;
                final room = ((box.maxHeight - top + MonthGrid.rowGap) / (MonthGrid.rowHeight + MonthGrid.rowGap)).floor();
                final events = day.events;
                final fits = events.length <= room;
                final shown = fits ? events.length : math.max(0, room - 1);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 26,
                      child: Row(
                        children: [
                          Flexible(
                            child: IgnorePointer(
                              child: FittedBox(fit: BoxFit.scaleDown, child: date),
                            ),
                          ),
                          if (closed) ...[
                            const SizedBox(width: Space.xs),
                            Expanded(
                              flex: 3,
                              child: IgnorePointer(
                                child: Text(
                                  day.closedLabel!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.caption.copyWith(color: c.textTertiary),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    for (var i = 0; i < shown; i++) ...[
                      if (i > 0) const SizedBox(height: MonthGrid.rowGap),
                      SizedBox(height: MonthGrid.rowHeight, child: _EventRow(events[i])),
                    ],
                    if (!fits)
                      Padding(
                        padding: EdgeInsets.only(top: shown > 0 ? MonthGrid.rowGap : 0),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Pressable(
                            onTap: day.onTap,
                            borderRadius: Radii.xs,
                            motion: PressMotion.none,
                            semanticLabel: '${events.length - shown} נוספים',
                            builder: (_, _) => SizedBox(
                              height: MonthGrid.rowHeight,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Center(
                                  widthFactor: 1,
                                  child: Text(
                                    'עוד ${events.length - shown}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.labelSmall.copyWith(color: c.textLink),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// One appointment or held time in a day: its start time and title on one line, coloured like its block on the hour grid.
class _EventRow extends StatelessWidget {
  const _EventRow(this.e);
  final TimeGridEvent e;

  static String _hhmm(int minutes) => '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color fill, Color ink) = timeGridEventColors(context, e);
    final tip = e.tooltip ?? [e.title, if (e.subtitle != null) e.subtitle!].join('\n');
    return AppContextMenu(
      entries: e.menu,
      child: Tooltip(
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
              decoration: BoxDecoration(color: fill, borderRadius: Radii.circular(Radii.xs)),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              // A narrow day (a small window) keeps the title and drops the time; the tooltip still has both.
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  children: [
                    if (box.maxWidth >= 96) ...[
                      Text(
                        // Times read left to right inside the right-to-left row.
                        '\u2066${_hhmm(e.start)}\u2069',
                        style: AppText.caption.copyWith(color: ink, fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                      const SizedBox(width: Space.xs),
                    ],
                    Expanded(
                      child: Text(
                        e.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.labelSmall.copyWith(color: e.blocked ? c.textSecondary : c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
