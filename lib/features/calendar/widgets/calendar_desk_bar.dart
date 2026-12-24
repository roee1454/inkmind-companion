import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';
import '../state/calendar_state.dart';
import 'calendar_widgets.dart';

/// The bar over the computer's calendar: back and forward, the dates on show, the way back to today, and at the far end
/// whose calendar it is and what it is filtered by.
class CalDeskBar extends ConsumerWidget {
  const CalDeskBar({super.key, required this.data, this.emptyDay = false, required this.onFilter});

  /// Null while there is nothing to choose from: loading, or a failure.
  final CalendarData? data;

  /// The day on show has no appointments: the grid under it stays, so the words stand here.
  final bool emptyDay;

  /// Opens the filter.
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final focus = ref.watch(calendarFocusProvider);
    final ctl = ref.read(calendarFocusProvider.notifier);
    final filters = ref.watch(calendarFiltersProvider);
    final today = dateOnly(ref.read(calendarClockProvider)());
    final (String title, bool away, String back, String forward) = switch (focus.view) {
      CalendarView.day => (longDate(focus.day), !sameDay(focus.day, today), 'היום הקודם', 'היום הבא'),
      CalendarView.week => (weekRangeWords(weekStart(focus.day)), weekStart(focus.day) != weekStart(today), 'השבוע הקודם', 'השבוע הבא'),
      CalendarView.month => (monthTitle(focus.month), focus.month != DateTime(today.year, today.month), 'החודש הקודם', 'החודש הבא'),
    };
    final data = this.data;
    final narrow = MediaQuery.sizeOf(context).width < Breakpoints.wide;
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          // In right-to-left "previous" is on the right and points right; the chevrons mirror themselves.
          CalNavButton(icon: AppIcons.back, label: back, onTap: () => ctl.step(-1)),
          CalNavButton(icon: AppIcons.forward, label: forward, onTap: () => ctl.step(1)),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleMedium.copyWith(fontSize: 20, height: 1.4, color: c.textBrand),
                  ),
                ),
                if (away) ...[
                  const SizedBox(width: Space.md),
                  AppButton(label: 'היום', size: AppButtonSize.small, style: AppButtonStyle.secondary, onPressed: ctl.today),
                ],
                if (emptyDay) ...[
                  const SizedBox(width: Space.md),
                  Flexible(
                    child: Text('אין תורים ביום הזה', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          if (data != null && data.staff.length > 1) ...[
            _Artists(data: data, staffId: focus.staffId, narrow: narrow, onChanged: ctl.setArtist),
            const SizedBox(width: 10),
          ],
          if (data != null && filters.active)
            _ActiveFilter(
              text: filterSummary(filters),
              maxWidth: narrow ? 240 : 360,
              onOpen: onFilter,
              onClear: ref.read(calendarFiltersProvider.notifier).clear,
            )
          else
            AppButton(
              label: 'סינון',
              icon: AppIcons.filter,
              size: AppButtonSize.small,
              style: AppButtonStyle.secondary,
              onPressed: data == null ? null : onFilter,
            ),
        ],
      ),
    );
  }
}

/// Whose calendar: all the names side by side while there is room for them, else a menu.
class _Artists extends StatelessWidget {
  const _Artists({required this.data, required this.staffId, required this.narrow, required this.onChanged});
  final CalendarData data;
  final String? staffId;
  final bool narrow;
  final ValueChanged<String?> onChanged;

  static const int _side = 4;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final names = [for (final s in data.staff) data.shortName(s)];
    // Two artists with one first name are told apart by their full names, which do not fit side by side.
    if (!narrow && names.length <= _side && names.every((n) => n.length <= 14)) {
      return AppSegmentedControl(
        shrink: true,
        options: ['כולם', ...names],
        marks: [null, for (final s in data.staff) personColors(s.id, dark: dark).$2],
        selectedIndex: staffId == null ? 0 : data.staff.indexWhere((s) => s.id == staffId) + 1,
        onChanged: (i) => onChanged(i == 0 ? null : data.staff[i - 1].id),
      );
    }
    final chosen = data.staffById(staffId);
    final label = chosen == null ? 'כל האמנים' : data.shortName(chosen);
    return AppMenuButton(
      entries: [
        AppMenuEntry(label: 'כל האמנים', checked: chosen == null, onSelected: () => onChanged(null)),
        for (final (i, s) in data.staff.indexed) AppMenuEntry(label: names[i], checked: s.id == staffId, onSelected: () => onChanged(s.id)),
      ],
      builder: (context, toggle) => Pressable(
        onTap: toggle,
        borderRadius: 18,
        semanticLabel: 'אמן: $label',
        builder: (_, pressed) => Container(
          height: 36,
          constraints: const BoxConstraints(maxWidth: 220),
          padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
          decoration: BoxDecoration(
            color: pressed ? c.bgSubtle : c.bgSurface,
            borderRadius: Radii.circular(18),
            border: Border.all(color: c.borderDefault, width: Strokes.thin),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (chosen == null)
                AppGlyphIcon(AppIcons.team, size: 20, color: c.textBrand)
              else
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: personColors(chosen.id, dark: dark).$2, width: 2)),
                ),
              const SizedBox(width: Space.sm),
              Flexible(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textBrand)),
              ),
              const SizedBox(width: Space.xs),
              AppGlyphIcon(AppIcons.chevronDown, size: 18, color: c.iconSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// The filter while it hides something: what it asks for, in place of its button. A click opens it, the cross clears it.
class _ActiveFilter extends StatelessWidget {
  const _ActiveFilter({required this.text, required this.maxWidth, required this.onOpen, required this.onClear});
  final String text;
  final double maxWidth;
  final VoidCallback onOpen;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 36,
      constraints: BoxConstraints(maxWidth: maxWidth),
      decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(18)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Pressable(
              onTap: onOpen,
              borderRadius: 18,
              semanticLabel: 'סינון (פעיל): $text',
              builder: (_, _) => SizedBox(
                height: 36,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 14),
                    AppGlyphIcon(AppIcons.filter, size: 18, color: c.textBrand),
                    const SizedBox(width: Space.sm),
                    Flexible(
                      child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textBrand)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AppIconButton(icon: AppIcons.close, onPressed: onClear, semanticLabel: 'ניקוי הסינון'),
        ],
      ),
    );
  }
}

/// The shape of the calendar's card while it loads.
class CalBoardSkeleton extends StatelessWidget {
  const CalBoardSkeleton({super.key, required this.view});
  final CalendarView view;

  /// How many blocks a cell shows, so the shape is not a chessboard.
  static const _fill = [2, 1, 2, 1, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 2, 1, 1, 2, 1, 1, 2, 1, 1, 1, 2, 1, 1, 1];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (int columns, int rows, double lead, double head) = switch (view) {
      CalendarView.month => (7, 5, 0, MonthGrid.headerHeight),
      CalendarView.week => (7, 4, WeekBoard.personWidth(context), TimeGrid.headerHeight),
      CalendarView.day => (4, 4, TimeGrid.gutter, TimeGrid.headerHeight),
    };
    final side = BorderSide(color: c.borderHair);
    return AppCard.flush(
      child: Semantics(
        label: 'היומן נטען',
        child: Column(
          children: [
            SizedBox(
              height: head,
              child: Row(
                children: [
                  SizedBox(width: lead),
                  for (var i = 0; i < columns; i++) const Expanded(child: Center(child: AppSkeleton.line(width: 64))),
                ],
              ),
            ),
            for (var r = 0; r < rows; r++)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (lead > 0)
                      Container(
                        width: lead,
                        decoration: BoxDecoration(border: Border(top: side)),
                        child: view == CalendarView.week ? const Center(child: AppSkeleton.circle(size: 38)) : null,
                      ),
                    for (var i = 0; i < columns; i++)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(border: BorderDirectional(top: side, start: side)),
                          child: ClipRect(
                            child: Column(
                              spacing: 5,
                              children: [
                                for (var k = 0; k < _fill[(r * columns + i) % _fill.length]; k++)
                                  Flexible(child: AppSkeleton(width: double.infinity, height: view == CalendarView.month ? 20 : 40, radius: 9)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
