import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_desk.dart';
import 'app_time_grid.dart';
import 'app_week_board.dart' show TimeGridMore;
import 'pressable.dart';

/// One day of a [MonthGrid].
class MonthGridDay {
  const MonthGridDay({required this.date, this.events = const [], this.inMonth = true, this.today = false, this.closedLabel, this.onTap});

  final DateTime date;

  /// The day's appointments and held time, in the order they happen. Each row shows its start time and title.
  final List<TimeGridEvent> events;

  /// A day of the month before or after, filling the first or last week: its date is quieter.
  final bool inMonth;

  /// The date stands on the brand colour, as in the [TimeGrid] header.
  final bool today;

  /// The day is shaded and says this (closed: Saturday, a holiday).
  final String? closedLabel;

  /// A click on the day itself, outside its rows; also the "more" link of a day with more rows than fit.
  final VoidCallback? onTap;
}

/// A month on a computer, on a card of its own like the [TimeGrid] of the week and the day: the days of the week across the
/// top (Sunday at the start edge), a row per week filling the height, and in each day its appointments as one-line rows
/// in the artist's colour (outlined while they wait for approval). A day with more than fit shows as many as it can and
/// "עוד N". Rows grow with the window and scroll once they would be shorter than [minWeekHeight].
class MonthGrid extends StatelessWidget {
  const MonthGrid({super.key, required this.weekdays, required this.days, this.minWeekHeight = 86});

  /// The seven column names, Sunday first.
  final List<String> weekdays;

  /// Whole weeks, Sunday to Saturday.
  final List<MonthGridDay> days;
  final double minWeekHeight;

  static const double headerHeight = 44;
  static const double rowGap = 3;

  /// The width of a last column that is closed all month (Saturday).
  static const double closedWidth = 76;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final weeks = (days.length / 7).ceil();
    final slim = [for (var i = 6; i < days.length; i += 7) days[i]].every((d) => d.closedLabel != null && d.events.isEmpty);
    Widget place(int i, Widget child) => i == 6 && slim ? SizedBox(width: closedWidth, child: child) : Expanded(child: child);
    return AppCard.flush(
      child: Column(
        children: [
          SizedBox(
            height: headerHeight,
            child: Row(
              children: [
                for (var i = 0; i < 7; i++) place(i, Text(weekdays[i], textAlign: TextAlign.center, style: context.under.copyWith(color: c.textSecondary))),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final height = math.max(minWeekHeight, box.maxHeight / weeks);
                final grid = Column(
                  children: [
                    for (var w = 0; w < weeks; w++)
                      SizedBox(
                        height: height,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < 7; i++) place(i, w * 7 + i < days.length ? _Day(day: days[w * 7 + i], first: i == 0) : const SizedBox.shrink()),
                          ],
                        ),
                      ),
                  ],
                );
                if (height * weeks <= box.maxHeight + 0.5) return grid;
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

  static const double _dateHeight = 24;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final closed = day.closedLabel != null;
    final date = Container(
      height: _dateHeight,
      padding: EdgeInsets.symmetric(horizontal: day.today ? 9 : 4),
      decoration: BoxDecoration(color: day.today ? c.actionPrimary : null, borderRadius: Radii.circular(Radii.md)),
      child: Text(
        // The first of a month names it, so a grid that starts in one month and ends in the next reads by itself.
        day.date.day == 1 ? '1.${day.date.month}' : '${day.date.day}',
        style: AppText.labelLarge.copyWith(
          fontSize: 15,
          height: _dateHeight / 15,
          color: day.today
              ? c.textOnPrimary
              : !day.inMonth || closed
              ? c.textTertiary
              : c.textBrand,
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: closed ? c.bgCanvas : null,
        border: BorderDirectional(top: BorderSide(color: c.borderHair), start: first ? BorderSide.none : BorderSide(color: c.borderHair)),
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
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: LayoutBuilder(
              builder: (context, box) {
                const row = TimeGridEventLine.height + MonthGrid.rowGap;
                final room = box.maxHeight - _dateHeight;
                final events = day.events;
                final fits = events.length * row <= room;
                final shown = fits ? events.length : math.max(0, ((room - TimeGridMore.height - MonthGrid.rowGap) / row).floor());
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: MonthGrid.rowGap,
                  children: [
                    IgnorePointer(
                      // A narrow cell keeps the date alone, smaller if it must; its ground still says that the day is closed.
                      child: box.maxWidth < 64
                          ? FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: date)
                          : Row(
                              spacing: Space.xs,
                              children: [
                                date,
                                if (closed)
                                  Expanded(
                                    child: Text(day.closedLabel!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.meta.copyWith(color: c.textTertiary)),
                                  ),
                              ],
                            ),
                    ),
                    for (final e in events.take(shown)) TimeGridEventLine(e),
                    if (!fits) TimeGridMore(count: events.length - shown, onTap: day.onTap),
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
