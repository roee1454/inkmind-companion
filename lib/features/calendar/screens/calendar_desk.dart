import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../ui/ui.dart';
import '../../onboarding/widgets/setup_strip.dart';
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';
import '../modals/artist_move_sheet.dart';
import '../modals/calendar_filter_sheet.dart';
import '../modals/calendar_sheet_frame.dart';
import '../modals/calendar_sheets.dart';
import '../modals/new_appointment_wizard.dart';
import '../state/calendar_state.dart';
import '../widgets/calendar_desk_bar.dart';
import '../widgets/calendar_week_grid.dart';

/// The calendar on a computer: the page's name with the views and what can be added, a bar with the dates, the artists and
/// the filter, and one card that fills the rest. The month has a row per week; the week a row per artist, or the hours of
/// the one artist chosen; the day the hours with a column per artist.
///
/// The arrow keys move a month, a week or a day (left is forward in right-to-left) and T returns to today.
class CalendarDesk extends ConsumerStatefulWidget {
  const CalendarDesk({super.key});

  @override
  ConsumerState<CalendarDesk> createState() => _CalendarDeskState();
}

class _CalendarDeskState extends ConsumerState<CalendarDesk> {
  final _keys = FocusNode(debugLabel: 'calendar');

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  /// Opens a dialog, and gives the arrow keys back to the calendar when it closes: a dialog of the whole window leaves
  /// nothing focused behind it.
  Future<void> _open(Widget sheet) => _back(showCalSheet<void>(context, sheet));

  Future<void> _back(Future<void> dialog) async {
    await dialog;
    // A link in the dialog may have led to another page, whose own focus this must not take.
    if (mounted && TickerMode.valuesOf(context).enabled) _keys.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final focus = ref.watch(calendarFocusProvider);
    final focusCtl = ref.read(calendarFocusProvider.notifier);
    final async = ref.watch(calendarDataProvider);
    final loaded = async.value;
    final filters = ref.watch(calendarFiltersProvider);
    final data = loaded == null ? null : filters.apply(loaded);
    final withOff = filters.statuses.isNotEmpty;

    return Scaffold(
      backgroundColor: context.ground,
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => focusCtl.step(1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => focusCtl.step(-1),
          const SingleActivator(LogicalKeyboardKey.keyT): focusCtl.today,
        },
        child: Focus(
          focusNode: _keys,
          autofocus: true,
          child: DeskPage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DeskTitle(
                  title: 'יומן',
                  actions: [
                    AppSegmentedControl(
                      shrink: true,
                      options: [for (final v in CalendarView.values) v.label],
                      selectedIndex: focus.view.index,
                      onChanged: (i) => focusCtl.setView(CalendarView.values[i]),
                    ),
                    AppButton(
                      label: 'חסימת זמן',
                      icon: AppIcons.clock,
                      style: AppButtonStyle.secondary,
                      onPressed: data == null ? null : () => _open(TimeBlockSheet(day: focus.day, staffId: focus.staffId)),
                    ),
                    AppButton(
                      label: 'תור חדש',
                      icon: AppIcons.plus,
                      onPressed: data == null ? null : () => _new(focus.day, focus.staffId),
                    ),
                  ],
                ),
                const SizedBox(height: _gap),
                CalDeskBar(
                  data: data,
                  onFilter: () => _back(showCalendarFilterSheet(context)),
                  emptyDay:
                      data != null &&
                      focus.view == CalendarView.day &&
                      !data.isClosed(focus.day) &&
                      CalDayGrid.count(data, focus.day, staffId: focus.staffId, withOff: withOff) == 0,
                ),
                const SizedBox(height: _gap),
                ..._notes(loaded),
                Expanded(child: _card(async, data, focus, withOff)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const double _gap = 18;

  void _new(DateTime day, String? staffId) => _open(NewAppointmentSheet(day: day, staffId: staffId));

  Widget _card(AsyncValue<CalendarData> async, CalendarData? data, CalendarFocus focus, bool withOff) {
    if (data == null) {
      if (!async.hasError || async.isLoading) return const AppCard.flush(child: AppLoading());
      final error = async.error;
      return _message(
        AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את היומן',
          description: error is AppError && error.code == AppError.network.code ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: ref.read(calendarDataProvider.notifier).retry,
        ),
      );
    }
    final now = ref.read(calendarClockProvider)();
    final focusCtl = ref.read(calendarFocusProvider.notifier);
    final actions = CalGridActions(
      onAppt: (a) => _back(showAppointmentDetails(context, a.id)),
      onBlock: (b) => _open(TimeBlockSheet(day: b.day, existing: b)),
      onMove: _confirmMove,
      menuFor: (a) => _menu(a, data),
    );
    switch (focus.view) {
      case CalendarView.month:
        return CalMonthBoard(data: data, month: focus.month, now: now, staffId: focus.staffId, withOff: withOff, actions: actions, onDay: focusCtl.openDay);
      case CalendarView.week:
        if (focus.staffId == null && CalWeekBoard.fits(data, focus.day, withOff: withOff)) {
          return CalWeekBoard(
            data: data,
            weekOf: focus.day,
            now: now,
            withOff: withOff,
            actions: actions,
            onDay: focusCtl.openDay,
            onNew: (day, staff) => _new(day, staff),
          );
        }
        return CalWeekGrid(
          data: data,
          weekOf: focus.day,
          now: now,
          staffId: focus.staffId,
          withOff: withOff,
          actions: actions,
          onDay: focusCtl.openDay,
          onNew: (day) => _new(day, focus.staffId),
        );
      case CalendarView.day:
        if (data.isClosed(focus.day) && CalDayGrid.count(data, focus.day, staffId: focus.staffId, withOff: withOff) == 0) {
          final closure = data.closureOn(focus.day);
          return _message(
            AppEmptyState(
              icon: AppIcons.closures,
              title: closure == null ? 'הסטודיו סגור בשבת' : 'הסטודיו סגור ביום הזה',
              description: closure == null ? 'ימי העבודה והשעות מוגדרים לכל אמן בהגדרות הצוות.' : '${closure.reason}. אפשר לקבוע תור ביום סגור רק באישור חריגה.',
            ),
          );
        }
        return CalDayGrid(
          data: data,
          day: focus.day,
          now: now,
          staffId: focus.staffId,
          withOff: withOff,
          actions: actions,
          onNew: (staff) => _new(focus.day, staff),
        );
    }
  }

  Widget _message(Widget child) => AppCard.flush(child: Center(child: SingleChildScrollView(child: child)));

  /// What concerns the whole calendar, between the bar and the card: no connection, the setup, Google.
  List<Widget> _notes(CalendarData? data) {
    final failed = [for (final a in data?.appointments ?? const <Appointment>[]) if (a.sync == GoogleSync.pushFailed && a.isOpen) a];
    final google = [
      if (data?.googleConnected == false)
        AppBanner(
          icon: AppIcons.calendar,
          title: 'יומן גוגל לא מחובר',
          message: 'תורים מסתנכרנים ליומן של כל אמן',
          actionLabel: 'חיבור יומן גוגל',
          onAction: () => context.push(Paths.team),
        ),
      if (failed.isNotEmpty)
        AppBanner(
          tone: FeedbackTone.danger,
          title: failed.length == 1 ? 'תור אחד לא עודכן ביומן גוגל' : '${failed.length} תורים לא עודכנו ביומן גוגל',
          message: failed.length == 1
              ? '${failed.first.clientName}, ${shortDate(failed.first.day)} ${failed.first.startText}. הוא נשמר כאן ואפשר לנסות שוב.'
              : 'הם נשמרו כאן ואפשר לנסות שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: _retrySync,
        ),
    ];
    return [
      if (data?.offline ?? false)
        const Padding(
          padding: EdgeInsets.only(bottom: _noteGap),
          child: AppBanner(message: 'אין חיבור. מציגים את היומן השמור.', tone: FeedbackTone.warning),
        ),
      const StudioSetupStrip(padding: EdgeInsets.only(bottom: _noteGap)),
      if (google.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: _noteGap),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [for (final b in google) Expanded(child: b)],
            ),
          ),
        ),
    ];
  }

  static const double _noteGap = 10;

  Future<void> _retrySync() async {
    try {
      await ref.read(calendarDataProvider.notifier).retryAllFailedSyncs();
      if (mounted) AppToast.show(context, 'הסנכרון נשלח שוב');
    } catch (e) {
      if (mounted) AppToast.show(context, e is AppError ? e.message : AppError.unexpected.message, tone: FeedbackTone.danger);
    }
  }

  /// An appointment dropped on a grid: the move sheet opens with the new time chosen, so nothing changes, and no customer
  /// hears of it, before a click on "העברה". Dropped on another artist it is the sheet that hands an appointment over, with
  /// that artist chosen.
  void _confirmMove(Appointment a, DateTime day, int minutes, String? staffId) => _open(
    staffId != null && staffId != a.staffId
        ? MoveToArtistSheet(id: a.id, staffId: staffId, day: day, minutes: minutes)
        : RescheduleSheet(id: a.id, day: day, minutes: minutes),
  );

  /// A right click on an appointment.
  List<AppMenuEntry> _menu(Appointment a, CalendarData data) => [
    AppMenuEntry(label: 'פרטי התור', icon: AppIcons.calendar, onSelected: () => _back(showAppointmentDetails(context, a.id))),
    if (a.isOpen) AppMenuEntry(label: 'העברת מועד', icon: AppIcons.clock, onSelected: () => _open(RescheduleSheet(id: a.id))),
    if (a.isOpen && data.staff.any((s) => s.id != a.staffId))
      AppMenuEntry(label: 'העברה למקעקע אחר', icon: AppIcons.team, onSelected: () => _open(MoveToArtistSheet(id: a.id))),
    if (a.chatId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: () => context.go('${Paths.chats}/${a.chatId}')),
    AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: () => context.go('${Paths.customers}/${a.customerId}')),
  ];
}
