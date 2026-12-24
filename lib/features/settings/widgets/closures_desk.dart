import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/logic/team_format.dart' show dayName, fullDate;
import '../logic/closures_logic.dart';
import '../logic/settings_format.dart';

/// The closed days on a computer: what is coming on one card, its date first, and what has passed on a narrow card beside
/// it. A click on a line (or a right click, "עריכה") opens it for editing, as the row does on a phone. The cards are as
/// high as their lines while everything fits the window; past that both fill it, and each has pages of its own.
class ClosuresDesk extends StatelessWidget {
  const ClosuresDesk({super.key, required this.upcoming, required this.past, required this.today, this.onOpen});

  final List<ClosureLine> upcoming;
  final List<ClosureLine> past;
  final DateTime today;

  /// Null for a viewer who only reads.
  final ValueChanged<ClosureLine>? onOpen;

  /// A card's height without its lines: the name over them and the room under them.
  static const double _around = 18 + 24 + 6 + Space.md;

  static double _linesHeight(int n) => n * (_Line.height + 1) - 1;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final fits = [upcoming, past].every((l) => _around + _linesHeight(l.length) <= box.maxHeight);
      Widget card(String title, List<ClosureLine> all, {required bool past}) {
        Widget lines(int start, int end) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = start; i < end; i++)
              _Line(all[i], today: today, past: past, beside: past && upcoming.isNotEmpty, divider: i < end - 1, onTap: onOpen == null ? null : () => onOpen!(all[i])),
          ],
        );
        return AppPanel(
          title: title,
          note: '${all.length}',
          fill: !fits,
          child: fits
              ? lines(0, all.length)
              : PagedList.table(
                  count: all.length,
                  // The hairline between two lines is counted with the second.
                  extentOf: (_, first) => _Line.height + (first ? 0 : 1),
                  pageBuilder: (_, start, end) => lines(start, end),
                ),
        );
      }

      final cards = _Cards(
        stretch: !fits,
        upcoming: upcoming.isEmpty ? null : card('קרובים', upcoming, past: false),
        past: past.isEmpty ? null : card('בעבר', past, past: true),
      );
      // Pulling the page down on a touch screen asks for the days again, also where nothing scrolls. The cards' shadows go
      // past the edge of what scrolls.
      return fits ? SingleChildScrollView(physics: const AlwaysScrollableScrollPhysics(), clipBehavior: Clip.none, child: cards) : cards;
    },
  );
}

bool _narrow(BuildContext context) => MediaQuery.sizeOf(context).width < Breakpoints.wide;

/// The two cards side by side; one alone takes the whole width.
class _Cards extends StatelessWidget {
  const _Cards({this.stretch = false, this.upcoming, this.past});

  final bool stretch;
  final Widget? upcoming;
  final Widget? past;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: stretch ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
    children: [
      if (upcoming case final card?) Expanded(child: card),
      if (upcoming != null && past != null) const SizedBox(width: DeskSizes.gap),
      if (past case final card?) upcoming == null ? Expanded(child: card) : SizedBox(width: _narrow(context) ? 260 : 360, child: card),
    ],
  );
}

/// One line: when it is, what it is, how far off, and the arrow that says it opens.
class _Line extends StatelessWidget {
  const _Line(this.line, {required this.today, required this.past, required this.beside, required this.divider, this.onTap});

  final ClosureLine line;
  final DateTime today;
  final bool past;

  /// On the narrow card. In a small window that has no room for the arrow, and how long ago it was stands on the name's own
  /// line, so that the date under it is read whole.
  final bool beside;
  final bool divider;
  final VoidCallback? onTap;

  /// Without the hairline under it.
  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final narrow = _narrow(context);
    final gap = SizedBox(width: narrow ? Space.sm : Space.md);
    final tight = beside && narrow;
    final quiet = AppText.bodySmall.copyWith(color: c.textSecondary);
    Widget two(String name, String under, {Color? ink, Widget? end}) => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: ink ?? c.textPrimary, height: 1.375)),
            ),
            if (end != null) ...[gap, end],
          ],
        ),
        Text(under, maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet),
      ],
    );
    final away = daysAway(line.day, today);
    final when = away == 0
        ? const StatusBadge(label: 'היום', tone: StatusTone.info, dot: false)
        : Text(daysAwayWords(away), maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet);
    return AppContextMenu(
      entries: [if (onTap != null) AppMenuEntry(label: 'עריכה', icon: AppIcons.edit, onSelected: onTap!)],
      child: DeskListRow(
        onTap: onTap,
        showDivider: divider,
        child: SizedBox(
          // The row keeps 9 above and under what it holds.
          height: height - 18,
          child: Row(
            children: [
              if (!past) ...[
                SizedBox(width: narrow ? 124 : 148, child: two(fullDate(line.day), dayName(line.day.weekday % 7))),
                gap,
              ],
              Expanded(
                child: past
                    ? two(line.name, closureDay(line.day), ink: c.textSecondary, end: tight ? when : null)
                    // A day behind is always one day, once; only what is coming says how long and whether it repeats.
                    : two(line.name, '${line.days == 1 ? 'יום אחד' : '${line.days} ימים'} · ${line.repeats}'),
              ),
              if (!tight) ...[
                gap,
                SizedBox(
                  width: narrow ? 88 : 104,
                  child: Align(alignment: onTap == null ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart, child: when),
                ),
              ],
              if (onTap != null && !tight) ...[const SizedBox(width: Space.sm), AppGlyphIcon(AppIcons.forward, size: 20, color: c.iconSecondary)],
            ],
          ),
        ),
      ),
    );
  }
}

/// The two cards while the days load.
class ClosuresDeskSkeleton extends StatelessWidget {
  const ClosuresDeskSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget two(double name, double under) => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.sm,
      children: [AppSkeleton(width: name, height: 14), AppSkeleton(width: under, height: 11)],
    );
    Widget card(int rows, {required bool past}) => AppCard.flush(
      child: Padding(
        padding: const EdgeInsets.only(top: 18, bottom: Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(DeskSizes.edge, 3, DeskSizes.edge, 9),
              child: Align(alignment: AlignmentDirectional.centerStart, child: AppSkeleton(width: past ? 56 : 76, height: 18)),
            ),
            for (var i = 0; i < rows; i++)
              DeskListRow(
                showDivider: i < rows - 1,
                child: SizedBox(
                  height: _Line.height - 18,
                  child: Row(
                    children: [
                      if (!past) SizedBox(width: _narrow(context) ? 132 : 160, child: Align(alignment: AlignmentDirectional.centerStart, child: two(104, 62))),
                      Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: two(80 + i * 37 % 50, past ? 130 : 110))),
                      const AppSkeleton(width: 62, height: 12),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      clipBehavior: Clip.none,
      child: _Cards(upcoming: card(6, past: false), past: card(3, past: true)),
    );
  }
}

/// On a computer, one card over the whole page for what is said instead of the days: that there are none, or that they did
/// not load ([whole]). Elsewhere only [child].
class ClosuresFrame extends StatelessWidget {
  const ClosuresFrame({super.key, required this.whole, required this.child});

  final bool whole;
  final Widget child;

  @override
  Widget build(BuildContext context) => whole && context.onDesk ? SizedBox.expand(child: AppCard.flush(child: child)) : child;
}
