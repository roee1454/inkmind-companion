import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../projects/state/projects_state.dart' show projectTitlesProvider;
import '../data/calendar_models.dart';
import '../logic/calendar_filter.dart';
import '../logic/calendar_format.dart';
import '../state/calendar_state.dart';
import '../widgets/calendar_week_grid.dart' show CalWeekGrid;

/// Opens the calendar's filter: on a phone a sheet of accordions for artist, status, price and project; on a computer a
/// dialog with everything in sight, without the artist, who has a control of their own over the calendar.
Future<void> showCalendarFilterSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: 'סינון היומן',
  subtitle: context.explain('בחירה מרובה בכל סעיף, בלי בחירה מוצג הכל'),
  body: const CalendarFilterBody(),
  footer: const CalendarFilterFooter(),
);

/// How many appointments the current day, week or month shows with the filters on.
int _shownCount(CalendarData data, CalendarFocus focus, CalendarFilters filters, {required bool wide}) {
  // The computer's grids leave out what will not take place, unless the filter asks for it.
  final all = !wide || filters.statuses.isNotEmpty;
  final shown = filters.apply(data).appointments.where((a) => (focus.staffId == null || a.staffId == focus.staffId) && (all || CalWeekGrid.shown(a)));
  return switch (focus.view) {
    CalendarView.day => shown.where((a) => sameDay(a.day, focus.day)).length,
    CalendarView.week => shown.where((a) => weekStart(a.day) == weekStart(focus.day)).length,
    CalendarView.month => shown.where((a) => a.day.year == focus.month.year && a.day.month == focus.month.month).length,
  };
}

class CalendarFilterFooter extends ConsumerWidget {
  const CalendarFilterFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focus = ref.watch(calendarFocusProvider);
    final filters = ref.watch(calendarFiltersProvider);
    final data = ref.watch(calendarDataProvider).value;
    final wide = AppMotion.isWide(context);
    final active = filters.active || (!wide && focus.staffId != null);
    final n = data == null ? null : _shownCount(data, focus, filters, wide: wide);
    final show = n == null ? 'הצגת תוצאות' : (n == 1 ? 'הצגת תור אחד' : 'הצגת $n תורים');
    if (wide) {
      return Row(children: [
        Flexible(child: AppButton(label: show, onPressed: () => Navigator.of(context).pop())),
        if (active) ...[
          const SizedBox(width: Space.sm),
          Flexible(child: AppButton(label: 'ניקוי כל הסינונים', style: AppButtonStyle.tertiary, onPressed: ref.read(calendarFiltersProvider.notifier).clear)),
        ],
      ]);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: show,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
        if (active) ...[
          const SizedBox(height: Space.sm),
          AppButton(
            label: 'ניקוי כל הסינונים',
            style: AppButtonStyle.tertiary,
            expand: true,
            onPressed: ref.read(calendarFiltersProvider.notifier).clearAll,
          ),
        ],
      ],
    );
  }
}

class CalendarFilterBody extends ConsumerWidget {
  const CalendarFilterBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final focus = ref.watch(calendarFocusProvider);
    final filters = ref.watch(calendarFiltersProvider);
    final data = ref.watch(calendarDataProvider).value;
    final titles = ref.watch(projectTitlesProvider);
    final ctl = ref.read(calendarFiltersProvider.notifier);
    if (data == null) return const Padding(padding: EdgeInsets.all(Space.lg), child: AppSkeleton.block(height: 112));

    final artist = data.staffById(focus.staffId);
    // Projects that have an appointment in the loaded window, so every option leads somewhere.
    final projects = <String, String>{
      for (final a in data.appointments)
        if (a.projectId != null && titles[a.projectId] != null) a.projectId!: titles[a.projectId]!,
    };
    final projectIds = projects.keys.toList()..sort((a, b) => projects[a]!.compareTo(projects[b]!));
    final noProjects = Text('אין פרויקטים עם תורים בתקופה הזאת', style: context.under.copyWith(color: c.textTertiary));

    if (AppMotion.isWide(context)) {
      Widget group(String title, List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.labelLarge.copyWith(color: c.textBrand)),
          const SizedBox(height: Space.xs),
          ...children,
        ],
      );
      Widget option(String label, bool on, VoidCallback flip) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Align(alignment: AlignmentDirectional.centerStart, child: AppCheckbox(label: label, value: on, onChanged: (_) => flip())),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.lg,
            children: [
              Expanded(child: group('סטטוס', [for (final s in ApptStatus.values) option(s.label, filters.statuses.contains(s), () => ctl.toggleStatus(s))])),
              Expanded(child: group('מחיר', [for (final b in PriceBand.values) option(b.label, filters.prices.contains(b), () => ctl.togglePrice(b))])),
            ],
          ),
          group('פרויקט', [
            if (projectIds.isEmpty) noProjects else for (final id in projectIds) option(projects[id]!, filters.projectIds.contains(id), () => ctl.toggleProject(id)),
          ]),
        ],
      );
    }

    String join(Iterable<String> items) => items.join(', ');

    return AppAccordion(
      allowMultiple: true,
      initiallyOpen: {
        if (focus.staffId != null) 0,
        if (filters.statuses.isNotEmpty) 1,
        if (filters.prices.isNotEmpty) 2,
        if (filters.projectIds.isNotEmpty) 3,
      },
      sections: [
        AppAccordionSection(
          title: 'אמן',
          count: artist == null ? 0 : 1,
          summary: artist == null ? null : data.shortName(artist),
          child: AppChoice<String?>(
            options: [('כל האמנים', null), for (final s in data.staff) (data.shortName(s), s.id)],
            value: focus.staffId,
            onChanged: (id) => ref.read(calendarFocusProvider.notifier).setArtist(id),
          ),
        ),
        AppAccordionSection(
          title: 'סטטוס',
          count: filters.statuses.length,
          summary: join([for (final s in ApptStatus.values) if (filters.statuses.contains(s)) s.label]),
          child: AppMultiChoice<ApptStatus>(
            options: [for (final s in ApptStatus.values) (s.label, s)],
            selected: filters.statuses,
            onChanged: (s, _) => ctl.toggleStatus(s),
          ),
        ),
        AppAccordionSection(
          title: 'מחיר',
          count: filters.prices.length,
          summary: join([for (final b in PriceBand.values) if (filters.prices.contains(b)) b.label]),
          child: AppMultiChoice<PriceBand>(
            options: [for (final b in PriceBand.values) (b.label, b)],
            selected: filters.prices,
            onChanged: (b, _) => ctl.togglePrice(b),
          ),
        ),
        AppAccordionSection(
          title: 'פרויקט',
          count: filters.projectIds.length,
          summary: join([for (final id in projectIds) if (filters.projectIds.contains(id)) projects[id]!]),
          child: projectIds.isEmpty
              ? noProjects
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final id in projectIds)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.xs),
                        child: AppCheckbox(label: projects[id], value: filters.projectIds.contains(id), onChanged: (_) => ctl.toggleProject(id)),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

}
