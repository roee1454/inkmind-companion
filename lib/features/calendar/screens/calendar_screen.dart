import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../onboarding/widgets/setup_strip.dart';
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';
import '../logic/calendar_slots.dart';
import '../modals/calendar_filter_sheet.dart';
import '../modals/calendar_sheet_frame.dart';
import '../modals/calendar_sheets.dart';
import '../modals/new_appointment_wizard.dart';
import '../state/calendar_state.dart';
import '../widgets/appointment_touch.dart';
import '../widgets/calendar_widgets.dart';
import 'calendar_desk.dart';

/// The calendar tab: appointments, time blocks and closures of the studio by month, week or day. The filter icon in the header
/// opens a sheet to filter by artist, status, price and project. On a computer it is [CalendarDesk].
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (AppMotion.isWide(context)) return const CalendarDesk();
    final c = context.colors;
    final focus = ref.watch(calendarFocusProvider);
    final focusCtl = ref.read(calendarFocusProvider.notifier);
    final async = ref.watch(calendarDataProvider);
    final loaded = async.value;
    final filters = ref.watch(calendarFiltersProvider);
    // Every view below reads the filtered data; the filters never touch what is loaded.
    final data = loaded == null ? null : filters.apply(loaded);
    final filtered = filters.active || focus.staffId != null;
    final today = dateOnly(ref.read(calendarClockProvider)());

    void newAppt() => showCalSheet<void>(
      context,
      NewAppointmentSheet(day: focus.day, staffId: focus.staffId),
    );
    void newBlock() => showCalSheet<void>(
      context,
      TimeBlockSheet(day: focus.day, staffId: focus.staffId),
    );

    final showToday = switch (focus.view) {
      CalendarView.day => !sameDay(focus.day, today),
      CalendarView.week => weekStart(focus.day) != weekStart(today),
      CalendarView.month => focus.month != DateTime(today.year, today.month),
    };
    String titleOf(CalendarFocus f) => switch (f.view) {
      CalendarView.day => longDate(f.day),
      CalendarView.week => weekRange(weekStart(f.day)),
      CalendarView.month => monthTitle(f.month),
    };

    // Which day, week or month is shown: it belongs to the header and stays while the list under it scrolls.
    final where = <Widget>[
      Row(
        children: [
          // In right-to-left "previous" is on the right and points right; the chevrons mirror themselves.
          CalNavButton(
            icon: AppIcons.back,
            label: 'הקודם',
            onTap: () => focusCtl.step(-1),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: showToday ? focusCtl.today : null,
              child: Column(
                children: [
                  // A finger turns it like the two buttons beside it.
                  PageTurn(
                    onTurn: focusCtl.step,
                    page: (_, by) => Text(
                      titleOf(by == 0 ? focus : focus.stepped(by)),
                      textAlign: TextAlign.center,
                      style: AppText.titleSmall.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  if (showToday)
                    Text(
                      'חזרה להיום',
                      style: AppText.caption.copyWith(
                        color: c.textLink,
                      ),
                    ),
                ],
              ),
            ),
          ),
          CalNavButton(
            icon: AppIcons.forward,
            label: 'הבא',
            onTap: () => focusCtl.step(1),
          ),
        ],
      ),
      const SizedBox(height: Space.md),
      if (data != null && focus.view == CalendarView.day) ...[
        // The strip is a week, so a finger turns it by a week: the same day of the one beside it.
        PageTurn(
          gutter: Space.lg,
          onTurn: (by) => focusCtl.pick(addDays(focus.day, 7 * by)),
          page: (_, by) {
            final day = addDays(focus.day, 7 * by);
            return CalDayStrip(
              data: data,
              weekOf: day,
              selected: day,
              today: today,
              staffId: focus.staffId,
              onSelect: focusCtl.pick,
            );
          },
        ),
        const SizedBox(height: Space.md),
      ],
    ];
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: Column(
        children: [
          AppTopBar(
            title: 'יומן',
            maxWidth: 720,
            notice: (data?.offline ?? false)
                ? Container(
                    width: double.infinity,
                    color: c.bgWarningSubtle,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.lg,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        AppGlyphIcon(
                          AppIcons.alertCircle,
                          size: 18,
                          color: c.textWarning,
                        ),
                        const SizedBox(width: Space.md),
                        Expanded(
                          child: Text(
                            'אין חיבור. מציגים את היומן השמור.',
                            style: AppText.labelMedium.copyWith(
                              color: c.textWarning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
            index: focus.view.index,
            onChanged: (i) => focusCtl.setView(CalendarView.values[i]),
            tabs: [for (final v in CalendarView.values) AppTabData(v.label)],
            actions: [
              AppIconButton(
                icon: AppIcons.filter,
                badge: filtered,
                onPressed: loaded == null ? null : () => showCalendarFilterSheet(context),
                semanticLabel: filtered ? 'סינון (פעיל)' : 'סינון',
              ),
              AppMenuButton(
                entries: [
                  AppMenuEntry(
                    label: 'תור חדש',
                    icon: AppIcons.calendar,
                    onSelected: newAppt,
                  ),
                  AppMenuEntry(
                    label: 'חסימת זמן',
                    icon: AppIcons.clock,
                    onSelected: newBlock,
                  ),
                ],
                builder: (context, toggle) => AppIconButton(
                  icon: AppIcons.plus,
                  onPressed: data == null ? null : toggle,
                  semanticLabel: 'הוספה',
                ),
              ),
            ],
          ),
          // Under the bar, not in it: the setup is about the studio, not this page.
          const StudioSetupStrip(),
          Padding(padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, 0), child: Column(children: where)),
          Expanded(
            child: UnderTopBar(child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: PullGroup(child: AppRefresh(
                  onRefresh: ref.read(calendarDataProvider.notifier).refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    // The end of the list clears what floats over the page (the navigation island).
                    padding: EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.xl + MediaQuery.paddingOf(context).bottom),
                    children: [
                      if (data != null && filtered) ...[
                        CalFilterSummary(
                          filters: filters,
                          artist: data.staffById(focus.staffId)?.firstName,
                          onClear: ref.read(calendarFiltersProvider.notifier).clearAll,
                          onOpen: () => showCalendarFilterSheet(context),
                        ),
                        const SizedBox(height: Space.sm),
                      ],
                      ..._banners(context, ref, loaded),
                      const SizedBox(height: Space.sm),
                      ..._body(context, ref, async, data, focus, today),
                    ],
                  ),
                )),
              ),
            )),
          ),
        ],
      ),
    );
  }

  List<Widget> _banners(
    BuildContext context,
    WidgetRef ref,
    CalendarData? data,
  ) {
    if (data == null) return const [];
    final failed = data.appointments
        .where((a) => a.sync == GoogleSync.pushFailed && a.isOpen)
        .length;
    return [
      if (data.googleConnected == false) ...[
        SizedBox(height: Space.sm),
        IntegrationCard(
          icon: AppIcons.calendar,
          title: 'יומן גוגל',
          description: 'תורים מסתנכרנים ליומן של כל אמן',
          status: IntegrationStatus.notConnected,
          onAction: () => context.push(Paths.team),
        ),
        const SizedBox(height: Space.md),
      ],
      if (failed > 0) ...[
        const SizedBox(height: Space.md),
        AppBanner(
          message: failed == 1
              ? 'תור אחד לא עודכן ביומן גוגל.'
              : '$failed תורים לא עודכנו ביומן גוגל.',
          tone: FeedbackTone.danger,
          actionLabel: 'ניסיון חוזר',
          onAction: () async {
            try {
              await ref
                  .read(calendarDataProvider.notifier)
                  .retryAllFailedSyncs();
              if (context.mounted) AppToast.show(context, 'הסנכרון נשלח שוב');
            } catch (e) {
              if (context.mounted)
                AppToast.show(
                  context,
                  e is AppError ? e.message : AppError.unexpected.message,
                  tone: FeedbackTone.danger,
                );
            }
          },
        ),
      ],
    ];
  }

  List<Widget> _body(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<CalendarData> async,
    CalendarData? shown,
    CalendarFocus focus,
    DateTime today,
  ) {
    final data = shown;
    if (data == null) {
      if (async.hasError) {
        final network =
            async.error is AppError &&
            (async.error as AppError).code == AppError.network.code;
        return [
          Center(
            child: AppEmptyState(
              icon: AppIcons.alertCircle,
              title: 'לא הצלחנו לטעון את היומן',
              description: network
                  ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
                  : 'יש בעיה בחיבור לשרת. נסו שוב.',
              tells: network,
              actionLabel: 'ניסיון חוזר',
              onAction: ref.read(calendarDataProvider.notifier).retry,
            ),
          ),
        ];
      }
      return [
        // In a list there is no room to fill: about what is left of the screen under the day's name.
        SizedBox(height: MediaQuery.sizeOf(context).height * 0.56, child: const AppLoading()),
      ];
    }
    return switch (focus.view) {
      CalendarView.day => _day(context, ref, data, focus),
      CalendarView.week => _week(context, ref, data, focus, today),
      CalendarView.month => _month(context, ref, data, focus, today),
    };
  }

  void _openAppt(BuildContext context, Appointment a) =>
      showAppointmentDetails(context, a.id);

  void _openBlock(BuildContext context, TimeBlock b) =>
      showCalSheet<void>(context, TimeBlockSheet(day: b.day, existing: b));

  /// A card of the list with its gestures, [gap] away from the next one.
  Widget _touch(CalendarData data, AgendaEntry e, {required double gap, required Widget child}) => e.appt != null
      ? AppointmentTouch(key: ValueKey(e.appt!.id), appt: e.appt!, artists: data.staff, gutter: Space.lg, gap: gap, child: child)
      : TimeBlockTouch(key: ValueKey(e.block!.id), block: e.block!, gutter: Space.lg, gap: gap, child: child);

  // ── day ──

  List<Widget> _day(
    BuildContext context,
    WidgetRef ref,
    CalendarData data,
    CalendarFocus focus,
  ) {
    final day = focus.day;
    final closure = data.closureOn(day);
    void newAppt() => showCalSheet<void>(
      context,
      NewAppointmentSheet(day: day, staffId: focus.staffId),
    );
    // What was booked on a closed day on purpose is shown, as on a computer.
    final booked = data.appointmentsOn(day, staffId: focus.staffId);
    if (closure != null && booked.isEmpty) {
      return [
        AppEmptyState(
          icon: AppIcons.closures,
          title: 'הסטודיו סגור ביום הזה',
          description: closure.reason,
          tells: closure.reason.isNotEmpty,
        ),
      ];
    }
    if (isSaturday(day) && booked.isEmpty) {
      return const [
        AppEmptyState(
          icon: AppIcons.closures,
          title: 'הסטודיו סגור בשבת',
          description: 'ימי העבודה והשעות מוגדרים לכל אמן בהגדרות הצוות.',
        ),
      ];
    }
    if (data.isClosed(day)) {
      return [
        Padding(padding: const EdgeInsets.only(bottom: Space.md), child: _closed(closure)),
        for (final a in booked)
          _touch(data, AgendaEntry.appt(a), gap: Space.md, child: CalApptTile(a, onTap: () => _openAppt(context, a))),
      ];
    }
    final entries = data.agendaOn(day, staffId: focus.staffId);
    if (entries.isEmpty) {
      final name = data.staffById(focus.staffId)?.firstName;
      return [
        AppEmptyState(
          icon: AppIcons.calendar,
          title: 'אין תורים ביום הזה',
          description: name == null
              ? 'היום פנוי. אפשר לקבוע תור חדש.'
              : 'ל$name אין תורים ביום הזה.',
          actionLabel: 'קביעת תור',
          onAction: newAppt,
        ),
      ];
    }
    final out = <Widget>[];
    int? lastEnd;
    for (final e in entries) {
      if (lastEnd != null && e.startMinutes - lastEnd >= 60)
        out.add(CalGapLabel(lastEnd, e.startMinutes));
      out.add(
        _touch(
          data,
          e,
          gap: Space.md,
          child: e.appt != null
              ? CalApptTile(e.appt!, onTap: () => _openAppt(context, e.appt!))
              : CalBlockTile(
                  e.block!,
                  onTap: () => _openBlock(context, e.block!),
                ),
        ),
      );
      lastEnd = lastEnd == null || e.endMinutes > lastEnd
          ? e.endMinutes
          : lastEnd;
    }
    final staffId = focus.staffId;
    if (staffId != null) {
      final now = ref.read(calendarClockProvider)();
      final slots = slotsFor(data, day, staffId, 60, now: now);
      if (slots.isNotEmpty) {
        out.addAll([
          const SizedBox(height: Space.md),
          SectionHeader(
            title: 'שעות פנויות',
            actionLabel: 'תור חדש',
            onAction: newAppt,
          ),
          const SizedBox(height: Space.sm),
          AppSlotGrid(
            slots: [for (final s in slots) AppSlot(s.text, taken: s.taken)],
            selected: null,
            columns: 4,
            onSelected: (_) => newAppt(),
          ),
        ]);
      }
    }
    return out;
  }

  Widget _closed(Closure? closure) => EventBlock(
    status: EventStatus.closure,
    title: closure?.reason ?? 'הסטודיו סגור בשבת',
    time: 'כל היום',
  );

  // ── week ──

  /// The seven days one after the other, each under its own line. A day with nothing in it is that line alone.
  List<Widget> _week(
    BuildContext context,
    WidgetRef ref,
    CalendarData data,
    CalendarFocus focus,
    DateTime today,
  ) {
    final days = [for (var i = 0; i < 7; i++) addDays(weekStart(focus.day), i)];
    final agenda = {for (final d in days) d: data.agendaOn(d, staffId: focus.staffId)};
    if (agenda.values.every((e) => e.isEmpty) && days.every((d) => data.closureOn(d) == null)) {
      return [
        AppEmptyState(
          icon: AppIcons.calendar,
          title: 'אין תורים השבוע',
          description: '',
          actionLabel: 'קביעת תור',
          onAction: () => showCalSheet<void>(context, NewAppointmentSheet(day: focus.day, staffId: focus.staffId)),
        ),
      ];
    }
    return [
      for (final d in days) ...[
        CalWeekDayLine(
          day: d,
          today: sameDay(d, today),
          note: data.isClosed(d)
              ? ['סגור', ?data.closureOn(d)?.reason].where((s) => s.isNotEmpty).join(' · ')
              : agenda[d]!.isEmpty
              ? 'אין תורים'
              : null,
          onTap: () => ref.read(calendarFocusProvider.notifier).openDay(d),
        ),
        for (final e in agenda[d]!) _touch(data, e, gap: Space.sm, child: _compact(context, e)),
        if (agenda[d]!.isNotEmpty) const SizedBox(height: Space.sm),
      ],
    ];
  }

  Widget _compact(BuildContext context, AgendaEntry e) => e.appt != null
      ? CalCompactTile(e.appt!, onTap: () => _openAppt(context, e.appt!))
      : EventBlock(
          status: EventStatus.closure,
          title: e.block!.reason,
          time: hhmm(e.block!.start),
          compact: true,
          onTap: () => _openBlock(context, e.block!),
        );

  // ── month ──

  List<Widget> _month(
    BuildContext context,
    WidgetRef ref,
    CalendarData data,
    CalendarFocus focus,
    DateTime today,
  ) {
    final c = context.colors;
    final entries = data.agendaOn(focus.day, staffId: focus.staffId);
    final closure = data.closureOn(focus.day);
    final booked = data.appointmentsOn(focus.day, staffId: focus.staffId);
    return [
      PageTurn(
        gutter: Space.lg,
        onTurn: ref.read(calendarFocusProvider.notifier).step,
        page: (_, by) {
          final at = by == 0 ? focus : focus.stepped(by);
          return CalMonthGrid(
            data: data,
            month: at.month,
            selected: at.day,
            today: today,
            staffId: focus.staffId,
            onSelect: ref.read(calendarFocusProvider.notifier).pick,
          );
        },
      ),
      const SizedBox(height: Space.lg),
      SectionHeader(
        title: longDate(focus.day),
        actionLabel: 'פתיחת היום',
        onAction: () =>
            ref.read(calendarFocusProvider.notifier).openDay(focus.day),
      ),
      if (data.isClosed(focus.day)) ...[
        if (closure != null || booked.isNotEmpty)
          Padding(padding: const EdgeInsets.only(bottom: Space.xs), child: _closed(closure))
        else
          Text(
            'סגור',
            style: context.under.copyWith(color: c.textTertiary),
          ),
        for (final a in booked) _touch(data, AgendaEntry.appt(a), gap: Space.xs, child: _compact(context, AgendaEntry.appt(a))),
      ] else if (entries.isEmpty)
        Text(
          'אין תורים',
          style: context.under.copyWith(color: c.textTertiary),
        )
      else
        for (final e in entries) _touch(data, e, gap: Space.xs, child: _compact(context, e)),
    ];
  }
}
