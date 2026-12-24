import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../onboarding/widgets/setup_strip.dart';
import '../data/calendar_models.dart';
import '../logic/calendar_filter.dart';
import '../logic/calendar_format.dart';
import '../logic/calendar_slots.dart';
import '../modals/artist_move_sheet.dart';
import '../modals/calendar_filter_sheet.dart';
import '../modals/calendar_sheet_frame.dart';
import '../modals/calendar_sheets.dart';
import '../modals/new_appointment_wizard.dart';
import '../state/calendar_state.dart';
import '../widgets/calendar_week_grid.dart';
import '../widgets/calendar_widgets.dart';

/// The calendar tab: appointments, time blocks and closures of the studio by month, week or day. The filter icon in the header
/// opens a sheet to filter by artist, status, price and project.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    final title = switch (focus.view) {
      CalendarView.day => longDate(focus.day),
      CalendarView.week => weekRange(weekStart(focus.day)),
      CalendarView.month => monthTitle(focus.month),
    };

    // On a computer every view fills the content area under one toolbar instead of a list in a phone-width column: the
    // month a row per week, the week an hour grid with a column per day, the day one with a column per artist.
    final desktop = AppMotion.isWide(context);

    return Scaffold(
      backgroundColor: context.ground,
      body: DeskPage(
        child: Column(
        children: [
          AppTopBar(
            title: 'יומן',
            maxWidth: desktop ? null : 720,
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
            tabs: const [
              AppTabData('חודש'),
              AppTabData('שבוע'),
              AppTabData('יום'),
            ],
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
          if (desktop)
            Expanded(
              child: UnderTopBar(
                child: _desktopGrid(context, ref, async, data, focus, title, showToday, filtered, filters),
              ),
            )
          else Expanded(
            child: UnderTopBar(child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: AppRefresh(
                  onRefresh: ref.read(calendarDataProvider.notifier).refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    // The end of the list clears what floats over the page (the navigation island).
                    padding: EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.xl + MediaQuery.paddingOf(context).bottom),
                    children: [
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
                                  Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    style: AppText.titleSmall.copyWith(
                                      color: c.textPrimary,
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
                      if (data != null && focus.view != CalendarView.month) ...[
                        CalDayStrip(
                          data: data,
                          weekOf: focus.day,
                          selected: focus.day,
                          today: today,
                          staffId: focus.staffId,
                          onSelect: focusCtl.pick,
                        ),
                        const SizedBox(height: Space.md),
                      ],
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
                ),
              ),
            )),
          ),
        ],
      ),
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
        const SizedBox(height: Space.md),
        IntegrationCard(
          icon: AppIcons.calendar,
          title: 'יומן גוגל',
          description: 'תורים מסתנכרנים ליומן של כל אמן',
          status: IntegrationStatus.notConnected,
          onAction: () => context.push(Paths.team),
        ),
      ],
      if (failed > 0) ...[
        const SizedBox(height: Space.md),
        AppBanner(
          message: failed == 1
              ? 'תור אחד לא עודכן ביומן גוגל. הוא נשמר כאן ואפשר לנסות שוב.'
              : '$failed תורים לא עודכנו ביומן גוגל. הם נשמרו כאן ואפשר לנסות שוב.',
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
              actionLabel: 'ניסיון חוזר',
              onAction: ref.read(calendarDataProvider.notifier).retry,
            ),
          ),
        ];
      }
      return [
        for (var i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: Space.sm),
            child: AppSkeleton.block(height: 112),
          ),
      ];
    }
    return switch (focus.view) {
      CalendarView.day => _day(context, ref, data, focus),
      CalendarView.week => _week(context, ref, data, focus),
      CalendarView.month => _month(context, ref, data, focus, today),
    };
  }

  /// The views on a computer: a toolbar row (previous, next, the range, back to today), then the month board or the hour
  /// grid filling the rest of the page. The arrow keys move a month, a week or a day (left is forward in right-to-left)
  /// and T returns to today.
  Widget _desktopGrid(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<CalendarData> async,
    CalendarData? data,
    CalendarFocus focus,
    String title,
    bool showToday,
    bool filtered,
    CalendarFilters filters,
  ) {
    final c = context.colors;
    final focusCtl = ref.read(calendarFocusProvider.notifier);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => focusCtl.step(1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => focusCtl.step(-1),
        const SingleActivator(LogicalKeyboardKey.keyT): focusCtl.today,
      },
      child: Focus(
        autofocus: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CalNavButton(
                    icon: AppIcons.back,
                    label: switch (focus.view) {
                      CalendarView.month => 'החודש הקודם',
                      CalendarView.week => 'השבוע הקודם',
                      CalendarView.day => 'היום הקודם',
                    },
                    onTap: () => focusCtl.step(-1),
                  ),
                  CalNavButton(
                    icon: AppIcons.forward,
                    label: switch (focus.view) {
                      CalendarView.month => 'החודש הבא',
                      CalendarView.week => 'השבוע הבא',
                      CalendarView.day => 'היום הבא',
                    },
                    onTap: () => focusCtl.step(1),
                  ),
                  const SizedBox(width: Space.sm),
                  Text(title, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
                  const Spacer(),
                  if (data != null && filtered) ...[
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: CalFilterSummary(
                          filters: filters,
                          artist: data.staffById(focus.staffId)?.firstName,
                          onClear: ref.read(calendarFiltersProvider.notifier).clearAll,
                          onOpen: () => showCalendarFilterSheet(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.md),
                  ],
                  if (showToday)
                    AppButton(label: 'היום', size: AppButtonSize.small, style: AppButtonStyle.secondary, onPressed: focusCtl.today),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _banners(context, ref, async.value)),
                ),
              ),
              const SizedBox(height: Space.md),
              Expanded(
                child: data == null
                    ? ListView(children: _body(context, ref, async, data, focus, dateOnly(ref.read(calendarClockProvider)())))
                    : focus.view == CalendarView.month
                    ? CalMonthBoard(
                        data: data,
                        month: focus.month,
                        now: ref.read(calendarClockProvider)(),
                        staffId: focus.staffId,
                        onAppt: (a) => _openAppt(context, a),
                        onBlock: (b) => _openBlock(context, b),
                        onDay: focusCtl.openDay,
                        menuFor: (a) => _apptMenu(context, a, data),
                      )
                    : focus.view == CalendarView.day
                    ? CalDayGrid(
                        data: data,
                        day: focus.day,
                        now: ref.read(calendarClockProvider)(),
                        staffId: focus.staffId,
                        onAppt: (a) => _openAppt(context, a),
                        onBlock: (b) => _openBlock(context, b),
                        onNew: (staff) => showCalSheet<void>(context, NewAppointmentSheet(day: focus.day, staffId: staff)),
                        onMove: (a, day, minutes, staff) => _confirmMove(context, a, day, minutes, staff),
                        menuFor: (a) => _apptMenu(context, a, data),
                      )
                    : CalWeekGrid(
                        data: data,
                        weekOf: focus.day,
                        now: ref.read(calendarClockProvider)(),
                        staffId: focus.staffId,
                        onAppt: (a) => _openAppt(context, a),
                        onBlock: (b) => _openBlock(context, b),
                        onDay: focusCtl.openDay,
                        onNew: (d) => showCalSheet<void>(context, NewAppointmentSheet(day: d, staffId: focus.staffId)),
                        onMove: (a, day, minutes, staff) => _confirmMove(context, a, day, minutes, staff),
                        menuFor: (a) => _apptMenu(context, a, data),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAppt(BuildContext context, Appointment a) =>
      showAppointmentDetails(context, a.id);

  void _openBlock(BuildContext context, TimeBlock b) =>
      showCalSheet<void>(context, TimeBlockSheet(day: b.day, existing: b));

  /// An appointment dropped on the grid: the move sheet opens with the new time chosen, so nothing changes, and no
  /// customer hears of it, before a click on "העברה". Dropped in another artist's column it is the sheet that hands an
  /// appointment over, with that artist chosen.
  void _confirmMove(BuildContext context, Appointment a, DateTime day, int minutes, String? staffId) => showCalSheet<void>(
    context,
    staffId != null && staffId != a.staffId
        ? MoveToArtistSheet(id: a.id, staffId: staffId, day: day, minutes: minutes)
        : RescheduleSheet(id: a.id, day: day, minutes: minutes),
  );

  /// A right click on an appointment in the grid.
  List<AppMenuEntry> _apptMenu(BuildContext context, Appointment a, CalendarData data) => [
    AppMenuEntry(label: 'פרטי התור', icon: AppIcons.calendar, onSelected: () => _openAppt(context, a)),
    if (a.isOpen) AppMenuEntry(label: 'העברת מועד', icon: AppIcons.clock, onSelected: () => showCalSheet<void>(context, RescheduleSheet(id: a.id))),
    if (a.isOpen && data.staff.any((s) => s.id != a.staffId))
      AppMenuEntry(label: 'העברה למקעקע אחר', icon: AppIcons.team, onSelected: () => showCalSheet<void>(context, MoveToArtistSheet(id: a.id))),
    if (a.chatId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: () => context.go('${Paths.chats}/${a.chatId}')),
    AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: () => context.go('${Paths.customers}/${a.customerId}')),
  ];

  // ── day ──

  List<Widget> _day(
    BuildContext context,
    WidgetRef ref,
    CalendarData data,
    CalendarFocus focus,
  ) {
    final c = context.colors;
    final day = focus.day;
    final closure = data.closureOn(day);
    void newAppt() => showCalSheet<void>(
      context,
      NewAppointmentSheet(day: day, staffId: focus.staffId),
    );
    if (closure != null) {
      return [
        AppEmptyState(
          icon: AppIcons.closures,
          title: 'הסטודיו סגור ביום הזה',
          description: closure.reason,
        ),
        const AppBanner(
          message: 'אפשר לקבוע תור ביום סגור רק באישור חריגה.',
          tone: FeedbackTone.info,
        ),
      ];
    }
    if (isSaturday(day)) {
      return const [
        AppEmptyState(
          icon: AppIcons.closures,
          title: 'הסטודיו סגור בשבת',
          description: 'ימי העבודה והשעות מוגדרים לכל אמן בהגדרות הצוות.',
        ),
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
    final appts = [
      for (final e in entries)
        if (e.appt != null) e.appt!,
    ];
    final open = appts.where((a) => a.isOpen).length;
    final pending = appts.where((a) => a.status == ApptStatus.pending).length;
    final blocks = entries.length - appts.length;
    final out = <Widget>[
      Wrap(
        spacing: Space.sm,
        runSpacing: Space.xs,
        children: [
          StatusBadge(
            label: '$open תורים פעילים',
            tone: StatusTone.info,
            dot: false,
          ),
          if (pending > 0)
            StatusBadge(
              label: '$pending ממתינים לאישור',
              tone: StatusTone.warning,
              dot: false,
            ),
          if (blocks > 0) StatusBadge(label: '$blocks חסימות זמן', dot: false),
        ],
      ),
      const SizedBox(height: Space.md),
    ];
    int? lastEnd;
    for (final e in entries) {
      if (lastEnd != null && e.startMinutes - lastEnd >= 60)
        out.add(CalGapLabel(lastEnd, e.startMinutes));
      out.add(
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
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
          const SizedBox(height: Space.sm),
          Text(
            'שעות עם קו אינן פנויות',
            style: AppText.caption.copyWith(color: c.textTertiary),
          ),
        ]);
      }
    }
    return out;
  }

  // ── week ──

  List<Widget> _week(
    BuildContext context,
    WidgetRef ref,
    CalendarData data,
    CalendarFocus focus,
  ) {
    final c = context.colors;
    final start = weekStart(focus.day);
    final out = <Widget>[];
    for (var i = 0; i < 7; i++) {
      final d = addDays(start, i);
      final closure = data.closureOn(d);
      final entries = data.agendaOn(d, staffId: focus.staffId);
      final count = entries.where((e) => e.appt?.isOpen ?? false).length;
      final closed = closure != null || isSaturday(d);
      out.add(
        SectionHeader(
          title: '${weekdayName(d)} · ${d.day}.${d.month}',
          actionLabel: closed || count == 0 ? null : '$count תורים',
          onAction: () => ref.read(calendarFocusProvider.notifier).openDay(d),
        ),
      );
      if (closure != null) {
        out.add(
          EventBlock(
            status: EventStatus.closure,
            title: closure.reason,
            time: 'כל היום',
            subtitle: 'הסטודיו סגור',
          ),
        );
      } else if (isSaturday(d)) {
        out.add(
          Text(
            'הסטודיו סגור',
            style: AppText.bodySmall.copyWith(color: c.textTertiary),
          ),
        );
      } else if (entries.isEmpty) {
        out.add(
          Text(
            'אין תורים',
            style: AppText.bodySmall.copyWith(color: c.textTertiary),
          ),
        );
      } else {
        for (final e in entries) {
          out.add(
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: _compact(context, e),
            ),
          );
        }
      }
      out.add(const SizedBox(height: Space.md));
    }
    return out;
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
    return [
      CalMonthGrid(
        data: data,
        month: focus.month,
        selected: focus.day,
        today: today,
        staffId: focus.staffId,
        onSelect: ref.read(calendarFocusProvider.notifier).pick,
      ),
      const SizedBox(height: Space.md),
      const CalLegend(),
      const SizedBox(height: Space.lg),
      SectionHeader(
        title: longDate(focus.day),
        actionLabel: 'פתיחת היום',
        onAction: () =>
            ref.read(calendarFocusProvider.notifier).openDay(focus.day),
      ),
      if (closure != null)
        EventBlock(
          status: EventStatus.closure,
          title: closure.reason,
          time: 'כל היום',
          subtitle: 'הסטודיו סגור',
        )
      else if (isSaturday(focus.day))
        Text(
          'הסטודיו סגור בשבת',
          style: AppText.bodySmall.copyWith(color: c.textTertiary),
        )
      else if (entries.isEmpty)
        Text(
          'אין תורים ביום הזה',
          style: AppText.bodySmall.copyWith(color: c.textTertiary),
        )
      else
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: _compact(context, e),
          ),
    ];
  }
}
