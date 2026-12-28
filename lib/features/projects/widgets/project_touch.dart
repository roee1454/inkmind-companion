import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart' show isAdminProvider, myStaffIdProvider;
import '../../../core/routing/app_links.dart';
import '../../../core/row_actions.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart' show CalCustomer;
import '../../calendar/modals/calendar_sheet_frame.dart' show showCalSheet;
import '../../calendar/modals/calendar_sheets.dart' show RescheduleSheet;
import '../../calendar/modals/new_appointment_wizard.dart';
import '../../calendar/state/calendar_state.dart' show calendarClockProvider;
import '../data/project_models.dart';
import '../logic/project_format.dart' show customerLabel;
import '../modals/project_booking_sheet.dart' show showProjectBooking;
import '../modals/project_estimate_sheet.dart' show sendEstimateLabel;
import '../modals/project_modals.dart';
import '../state/projects_state.dart';

/// What staff do with a project from its card. The card knows where the project stands; what a sheet needs beyond that
/// (its appointments, its price) is loaded when it is asked for.
class ProjectCardActions extends RowActions {
  ProjectCardActions(super.context, this.project, {required this.open});

  final ProjectRow project;
  final VoidCallback open;

  /// The server's rule: owners and admins every project, an artist their own and those nobody has yet.
  bool get _manages => app.read(isAdminProvider) || project.staffId == null || project.staffId == app.read(myStaffIdProvider);

  bool get _edits => _manages && !project.closed;
  bool get _planned => project.nextAppointmentAt != null;

  /// The consultation or the quote is behind them and nothing is booked, or a session is done and the next one is not.
  bool get _bookable => _edits && !_planned && project.awaitingClose == null && const {'consultation_done', 'quoted', 'in_progress'}.contains(project.stage);
  bool get _estimable => _edits && !_planned && project.conversationId != null && const {'consultation_done', 'quoted'}.contains(project.stage);

  Future<void> _with(FutureOr<void> Function(BuildContext context, ProjectDetail detail) then) async {
    // Held while it loads: nobody else may be looking at this project.
    final held = app.listen(projectDetailProvider(project.projectId), (_, _) {});
    ProjectDetail? detail;
    try {
      await attempt(() async => detail = await app.read(projectDetailProvider(project.projectId).future));
    } finally {
      held.close();
    }
    if (detail != null && page.mounted) await then(context.mounted ? context : page, detail!);
  }

  void closeSession() => showCloseSession(context, project.awaitingClose!.appointmentId);
  void chat() => AppLinks.chat(context, project.conversationId!);
  void customer() => AppLinks.customer(context, project.customerId);
  Future<void> book() => _with(showProjectBooking);
  Future<void> run(ProjectAction action) => _with((context, detail) => runProjectAction(context, detail, action));

  /// The appointment that is planned next.
  Future<void> next() => _with((context, detail) {
    final now = app.read(calendarClockProvider)();
    final ahead = [for (final a in detail.timeline) if ((a.status == 'pending' || a.status == 'confirmed') && a.start.isAfter(now)) a]..sort((a, b) => a.start.compareTo(b.start));
    ahead.isEmpty ? open() : AppLinks.appointment(context, ahead.first.id);
  });

  @override
  List<PullAction> get left => [
    if (project.conversationId != null) PullAction(label: 'שיחה', icon: AppIcons.chat, onDone: chat),
    PullAction(label: 'לקוח', icon: AppIcons.user, onDone: customer),
  ];

  /// The project's next step first, then its details.
  @override
  List<PullAction> get right => [
    if (project.awaitingClose != null) PullAction(label: 'סגירה', icon: AppIcons.check, onDone: closeSession),
    if (project.stage == 'consultation_done' && _estimable) PullAction(label: 'הערכה', icon: AppIcons.send, onDone: () => run(ProjectAction.estimate)),
    if (_bookable) PullAction(label: 'קביעה', icon: AppIcons.calendar, onDone: book),
    if (_planned) PullAction(label: 'התור', icon: AppIcons.calendar, onDone: next),
    if (_edits) PullAction(label: 'עריכה', icon: AppIcons.edit, onDone: () => run(ProjectAction.edit)),
    if (project.closed && _manages) PullAction(label: 'פתיחה', icon: AppIcons.refresh, onDone: () => run(ProjectAction.reopen)),
  ].take(2).toList();

  @override
  List<AppMenuEntry> get menu => [
    AppMenuEntry(label: 'פתיחת הפרויקט', icon: AppIcons.folder, onSelected: open),
    if (project.awaitingClose != null) AppMenuEntry(label: 'סגירת סשן', icon: AppIcons.check, onSelected: closeSession),
    if (_estimable) AppMenuEntry(label: project.stage == 'quoted' ? 'שליחת הערכה חדשה' : sendEstimateLabel, icon: AppIcons.send, onSelected: () => run(ProjectAction.estimate)),
    if (_bookable) AppMenuEntry(label: 'קביעת סשן', icon: AppIcons.calendar, onSelected: book),
    if (_planned) AppMenuEntry(label: 'התור הבא', icon: AppIcons.calendar, onSelected: next),
    if (project.conversationId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: chat),
    AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: customer),
    if (_edits) ...[
      AppMenuEntry(label: 'עריכת פרטים', icon: AppIcons.edit, onSelected: () => run(ProjectAction.edit)),
      AppMenuEntry(label: 'העברה למקעקע אחר', icon: AppIcons.team, onSelected: () => run(ProjectAction.moveArtist)),
      AppMenuEntry(label: 'סימון כהושלם', icon: AppIcons.checkCircle, onSelected: () => run(ProjectAction.complete)),
      AppMenuEntry(label: 'סימון כאבוד', icon: AppIcons.close, danger: true, onSelected: () => run(ProjectAction.lost)),
    ],
    if (project.closed && _manages) AppMenuEntry(label: 'פתיחה מחדש', icon: AppIcons.refresh, onSelected: () => run(ProjectAction.reopen)),
  ];
}

/// A customer who asked something and has no project yet: across to the conversation, or on to a first appointment.
class LeadActions extends RowActions {
  LeadActions(super.context, this.lead);

  final LeadRow lead;

  void chat() => AppLinks.chat(context, lead.conversationId!);
  void customer() => AppLinks.customer(context, lead.customerId);
  void book() => showCalSheet<void>(
    context,
    NewAppointmentSheet(day: app.read(calendarClockProvider)(), customer: CalCustomer(id: lead.customerId, name: customerLabel(lead.name, lead.phone), phone: lead.phone)),
  );

  @override
  List<PullAction> get left => [
    if (lead.conversationId != null) PullAction(label: 'שיחה', icon: AppIcons.chat, onDone: chat),
    PullAction(label: 'לקוח', icon: AppIcons.user, onDone: customer),
  ];

  @override
  List<PullAction> get right => [PullAction(label: 'תור', icon: AppIcons.calendar, onDone: book)];

  @override
  List<AppMenuEntry> get menu => [
    if (lead.conversationId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: chat),
    AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: customer),
    AppMenuEntry(label: 'קביעת תור', icon: AppIcons.calendar, onSelected: book),
  ];
}

/// An appointment on the project's own page.
class ProjectApptActions extends RowActions {
  ProjectApptActions(super.context, this.appt, {required this.manages, required this.moveToProject});

  final ProjectAppt appt;
  final bool manages;

  /// Opens the sheet that puts it in another project.
  final VoidCallback moveToProject;

  bool get _open => appt.status == 'pending' || appt.status == 'confirmed';
  bool get _waits => manages && appt.awaitingClose(app.read(calendarClockProvider)());

  void details() => AppLinks.appointment(context, appt.id);
  void closeSession() => showCloseSession(context, appt.id);
  void reschedule() => showCalSheet<void>(context, RescheduleSheet(id: appt.id));

  @override
  List<PullAction> get left => [PullAction(label: 'פרטים', icon: AppIcons.eye, onDone: details)];

  @override
  List<PullAction> get right => [
    if (_waits) PullAction(label: 'סגירה', icon: AppIcons.check, onDone: closeSession),
    if (manages && _open) PullAction(label: 'מועד', icon: AppIcons.clock, onDone: reschedule),
  ];

  @override
  List<AppMenuEntry> get menu => [
    AppMenuEntry(label: 'פרטי התור', icon: AppIcons.calendar, onSelected: details),
    if (_waits) AppMenuEntry(label: 'סגירת סשן', icon: AppIcons.check, onSelected: closeSession),
    if (manages && _open) AppMenuEntry(label: 'העברת מועד', icon: AppIcons.clock, onSelected: reschedule),
    if (manages) AppMenuEntry(label: 'העברה לפרויקט אחר', icon: AppIcons.folder, onSelected: moveToProject),
  ];
}
