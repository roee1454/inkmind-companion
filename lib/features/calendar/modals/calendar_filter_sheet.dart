import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../projects/state/projects_state.dart' show projectTitlesProvider;
import '../data/calendar_models.dart';
import '../logic/calendar_filter.dart';
import '../logic/calendar_format.dart';
import '../state/calendar_state.dart';

/// Opens the calendar's filter sheet (a bottom sheet on a phone, a dialog on a computer): accordions for artist, status,
/// price and project.
Future<void> showCalendarFilterSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: 'סינון היומן',
  subtitle: 'בחירה מרובה בכל סעיף, בלי בחירה מוצג הכל',
  body: const CalendarFilterBody(),
  footer: const CalendarFilterFooter(),
);

/// How many appointments the current day, week or month shows with the filters on.
int _shownCount(CalendarData data, CalendarFocus focus, CalendarFilters filters) {
  final shown = filters.apply(data).appointments.where((a) => focus.staffId == null || a.staffId == focus.staffId);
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
    final active = filters.active || focus.staffId != null;
    final n = data == null ? null : _shownCount(data, focus, filters);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: n == null ? 'הצגת תוצאות' : (n == 1 ? 'הצגת תור אחד' : 'הצגת $n תורים'),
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

  String _artist(List<CalStaff> staff, CalStaff s) => staff.where((o) => o.firstName == s.firstName).length > 1 ? s.name : s.firstName;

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
          summary: artist == null ? null : _artist(data.staff, artist),
          child: AppChoice<String?>(
            options: [('כל האמנים', null), for (final s in data.staff) (_artist(data.staff, s), s.id)],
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
              ? Text('אין פרויקטים עם תורים בתקופה הזאת', style: AppText.bodySmall.copyWith(color: c.textTertiary))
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
