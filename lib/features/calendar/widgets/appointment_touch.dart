import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../core/row_actions.dart';
import '../../../ui/ui.dart';
import '../../customers/modals/blacklist_modals.dart' show offerBlacklistAfterNoShow;
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';
import '../modals/appointment_edit_sheet.dart';
import '../modals/artist_move_sheet.dart';
import '../modals/calendar_sheet_frame.dart';
import '../modals/calendar_sheets.dart';
import '../state/calendar_state.dart';

/// What staff do with an appointment from its card, without opening it.
///
/// A pull that the customer hears of (confirmed, did not come, cancelled) asks first, because what was sent cannot be
/// taken back.
class AppointmentActions extends RowActions {
  AppointmentActions(super.context, this.appt, {required this.now, this.artists = const [], this.back});

  final Appointment appt;
  final DateTime now;
  final List<CalStaff> artists;

  /// On a computer: gives the keys back to the calendar once a dialog has closed.
  final Future<void> Function(Future<void> dialog)? back;

  bool get _started => !appt.start.isAfter(now);
  bool get _otherArtists => artists.any((s) => s.id != appt.staffId);

  void _show(Future<void> dialog) => unawaited(back?.call(dialog) ?? dialog);
  void _sheet(Widget sheet) => _show(showCalSheet<void>(context, sheet));

  Future<bool> _set(ApptStatus to, String done, {ApptStatus? undo}) {
    final ctl = app.read(calendarDataProvider.notifier);
    return attempt(() => ctl.setStatus(appt, to), done: done, undo: undo == null ? null : () => ctl.setStatus(appt, undo));
  }

  void details() => _show(showAppointmentDetails(context, appt.id));
  void move() => _sheet(RescheduleSheet(id: appt.id));
  void edit() => _sheet(EditAppointmentSheet(appointment: appt));
  void close() => _sheet(CloseSessionSheet(id: appt.id));
  void chat() => AppLinks.chat(context, appt.chatId!);
  void customer() => AppLinks.customer(context, appt.customerId);
  void project() => AppLinks.project(context, appt.projectId!);

  /// Confirmed. A customer whose appointment is still ahead gets a message about it.
  Future<void> confirm() async {
    if (!_started) {
      final yes = await showAppDialog(
        context,
        title: 'לאשר את התור?',
        subtitle: '${appt.clientName} · ${shortDate(appt.day)}, ${appt.startText}',
        body: appt.chatId == null ? 'המועד יישמר ביומן וביומן גוגל.' : 'המועד יישמר ביומן, והלקוח יקבל על זה הודעה.',
        confirmLabel: 'אישור התור',
        cancelLabel: 'חזרה',
      );
      if (yes != true) return;
    }
    await _set(ApptStatus.confirmed, appt.status == ApptStatus.pending ? 'התור אושר' : 'התור הוחזר לאושר');
  }

  /// A consultation that took place: there is no price to close it with.
  Future<void> complete() => _set(ApptStatus.completed, 'הייעוץ סומן כהושלם', undo: appt.status);

  Future<void> restore() => _set(ApptStatus.pending, 'התור שוחזר וממתין לאישור');

  Future<void> cancel() async {
    if (await confirmCancelAppointment(context, appt)) await _set(ApptStatus.cancelled, 'התור בוטל');
  }

  Future<void> noShow() async {
    final yes = await showAppDialog(
      context,
      title: 'הלקוח לא הגיע?',
      subtitle: '${appt.clientName} · ${shortDate(appt.day)}, ${appt.startText}',
      // The server writes to the customer only within a day of the appointment.
      body: appt.chatId == null || now.difference(appt.start) > const Duration(hours: 24)
          ? 'התור יסומן כ"לא הגיע".'
          : 'התור יסומן כ"לא הגיע", והלקוח יקבל הודעה עם הצעה למועד חדש.',
      confirmLabel: 'לא הגיע',
      cancelLabel: 'חזרה',
    );
    if (yes != true || !await _set(ApptStatus.noShow, 'התור סומן כ"לא הגיע"')) return;
    if (app.read(blacklistOfProvider(appt.customerId)) == null && page.mounted) {
      await offerBlacklistAfterNoShow(page, customerId: appt.customerId, customerName: appt.clientName);
    }
  }

  @override
  List<PullAction> get left => [
    if (appt.chatId != null) PullAction(label: 'שיחה', icon: AppIcons.chat, onDone: chat),
    PullAction(label: 'לקוח', icon: AppIcons.user, onDone: customer),
  ];

  /// The next thing that happens to the appointment, by where it stands and whether its time has come.
  @override
  List<PullAction> get right {
    final move = PullAction(label: 'מועד', icon: AppIcons.clock, onDone: this.move);
    final missed = PullAction(label: 'לא הגיע', icon: AppIcons.close, onDone: noShow);
    return switch (appt.status) {
      ApptStatus.pending => [PullAction(label: 'אישור', icon: AppIcons.check, onDone: confirm), _started ? missed : move],
      ApptStatus.confirmed when !_started => [move, PullAction(label: 'עריכה', icon: AppIcons.edit, onDone: edit)],
      ApptStatus.confirmed => [
        if (appt.kind.billable) PullAction(label: 'סגירה', icon: AppIcons.check, onDone: close) else PullAction(label: 'הושלם', icon: AppIcons.check, onDone: complete),
        missed,
      ],
      ApptStatus.completed => [if (appt.projectId != null) PullAction(label: 'פרויקט', icon: AppIcons.folder, onDone: project)],
      ApptStatus.noShow => [PullAction(label: 'הגיע', icon: AppIcons.check, onDone: confirm)],
      ApptStatus.cancelled => [PullAction(label: 'שחזור', icon: AppIcons.refresh, onDone: restore)],
    };
  }

  @override
  List<AppMenuEntry> get menu {
    final confirmed = appt.status == ApptStatus.confirmed;
    return [
      AppMenuEntry(label: 'פרטי התור', icon: AppIcons.calendar, onSelected: details),
      if (appt.status == ApptStatus.pending) AppMenuEntry(label: 'אישור התור', icon: AppIcons.check, onSelected: confirm),
      if (confirmed && appt.kind.billable) AppMenuEntry(label: 'סגירת סשן', icon: AppIcons.check, onSelected: close),
      if (confirmed && !appt.kind.billable) AppMenuEntry(label: 'סימון כהושלם', icon: AppIcons.check, onSelected: complete),
      if (appt.status == ApptStatus.noShow) AppMenuEntry(label: 'החזרה לאושר', icon: AppIcons.check, onSelected: confirm),
      if (appt.status == ApptStatus.cancelled) AppMenuEntry(label: 'שחזור התור', icon: AppIcons.refresh, onSelected: restore),
      if (appt.isOpen) ...[
        AppMenuEntry(label: 'העברת מועד', icon: AppIcons.clock, onSelected: move),
        AppMenuEntry(label: 'עריכת פרטי התור', icon: AppIcons.edit, onSelected: edit),
        if (_otherArtists) AppMenuEntry(label: 'העברה למקעקע אחר', icon: AppIcons.team, onSelected: () => _sheet(MoveToArtistSheet(id: appt.id))),
      ],
      if (appt.chatId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: chat),
      AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: customer),
      if (appt.projectId != null) AppMenuEntry(label: 'פתיחת הפרויקט', icon: AppIcons.folder, onSelected: project),
      if (appt.isOpen && _started) AppMenuEntry(label: 'לא הגיע', icon: AppIcons.close, danger: true, onSelected: noShow),
      if (appt.isOpen) AppMenuEntry(label: 'ביטול התור', icon: AppIcons.trash, danger: true, onSelected: cancel),
    ];
  }
}

/// What staff do with a time block from its card.
class TimeBlockActions extends RowActions {
  TimeBlockActions(super.context, this.block);

  final TimeBlock block;

  void open() => showCalSheet<void>(context, TimeBlockSheet(day: block.day, existing: block));

  Future<void> remove() async {
    if (await confirmRemoveBlock(context, block)) await attempt(() => app.read(calendarDataProvider.notifier).removeBlock(block), done: 'החסימה נמחקה');
  }

  @override
  List<PullAction> get right => [PullAction(label: 'מחיקה', icon: AppIcons.trash, onDone: remove)];

  @override
  List<AppMenuEntry> get menu => [
    AppMenuEntry(label: 'פרטי החסימה', icon: AppIcons.clock, onSelected: open),
    AppMenuEntry(label: 'מחיקת החסימה', icon: AppIcons.trash, danger: true, onSelected: remove),
  ];
}

/// An appointment's card on the phone's calendar, with its gestures around it.
class AppointmentTouch extends ConsumerWidget {
  const AppointmentTouch({super.key, required this.appt, this.artists = const [], required this.gutter, required this.gap, required this.child});

  final Appointment appt;
  final List<CalStaff> artists;
  final double gutter;
  final double gap;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Read while the card shows, so that after a no-show it is known whether the customer is marked already.
    ref.watch(blacklistOfProvider(appt.customerId));
    final actions = AppointmentActions(context, appt, now: ref.watch(calendarClockProvider)(), artists: artists);
    return AppTouchRow(left: actions.left, right: actions.right, menu: () => actions.menu, gutter: gutter, gap: gap, child: child);
  }
}

/// The same for a time block.
class TimeBlockTouch extends StatelessWidget {
  const TimeBlockTouch({super.key, required this.block, required this.gutter, required this.gap, required this.child});

  final TimeBlock block;
  final double gutter;
  final double gap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final actions = TimeBlockActions(context, block);
    return AppTouchRow(right: actions.right, menu: () => actions.menu, gutter: gutter, gap: gap, child: child);
  }
}
