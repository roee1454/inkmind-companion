import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/calendar/modals/calendar_sheets.dart' show showAppointmentDetails;
import '../../features/calendar/state/calendar_state.dart' show calendarFocusProvider;
import '../../features/team/sheets/member_sheet.dart' show showMemberSheet;
import '../../theme/app_tokens.dart' show Breakpoints;
import 'route_guard.dart' show Paths;

/// The links between the records of the app: one way to open a customer, a project, a conversation, a team member, a
/// day of the calendar or an appointment from wherever its name is shown.
///
/// On a computer a record opens beside its list, in place of the page shown, and the browser's back returns. On a phone
/// it opens as a page over the current one. A link that stands inside a sheet passes `leaveSheet: true`: the sheet
/// closes first, so it is not left open under the page.
abstract final class AppLinks {
  static String customerPath(String customerId) => '${Paths.customers}/$customerId';
  static String projectPath(String projectId) => '${Paths.projects}/$projectId';
  static String chatPath(String conversationId) => '${Paths.chats}/$conversationId';

  /// The team page with this member open: beside the list on a computer, as a sheet on a phone.
  static String memberPath(String staffId) => Uri(path: Paths.team, queryParameters: {memberParam: staffId}).toString();

  /// The calendar on [day], in the day view, showing [staffId] alone or, without one, everybody.
  static String calendarPath(DateTime day, {String? staffId}) =>
      Uri(path: Paths.calendar, queryParameters: {dayParam: dayText(day), staffParam: ?staffId}).toString();

  static const memberParam = 'member';
  static const dayParam = 'day';
  static const staffParam = 'staff';

  static String dayText(DateTime day) => '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  /// The day an address names (`2026-12-29`), or null when it names none or the text is not a date.
  static DateTime? dayOf(String? text) {
    final m = text == null ? null : RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
    if (m == null) return null;
    final day = DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    // DateTime rolls an impossible date over (the 31st of February): such an address names no day.
    return dayText(day) == text ? day : null;
  }

  static void customer(BuildContext context, String customerId, {bool leaveSheet = false}) =>
      open(context, customerPath(customerId), leaveSheet: leaveSheet);

  static void project(BuildContext context, String projectId, {bool leaveSheet = false}) => open(context, projectPath(projectId), leaveSheet: leaveSheet);

  static void chat(BuildContext context, String conversationId, {bool leaveSheet = false}) => open(context, chatPath(conversationId), leaveSheet: leaveSheet);

  static void member(BuildContext context, String staffId, {bool leaveSheet = false}) {
    final router = GoRouter.of(context);
    final wide = _wide(context);
    if (leaveSheet) Navigator.of(context).pop();
    if (wide) return router.go(memberPath(staffId));
    // A phone shows a member in a sheet, over whatever page is open.
    final over = leaveSheet ? _rootContext(router) : context;
    if (over != null) showMemberSheet(over, staffId);
  }

  static void calendarDay(BuildContext context, DateTime day, {String? staffId, bool leaveSheet = false}) {
    final router = GoRouter.of(context);
    final focus = ProviderScope.containerOf(context, listen: false).read(calendarFocusProvider.notifier);
    if (leaveSheet) Navigator.of(context).pop();
    // The address alone would not move a calendar that already stands on it, after the user walked to another day.
    focus
      ..openDay(day)
      ..setArtist(staffId);
    router.go(calendarPath(day, staffId: staffId));
  }

  /// The appointment's details, as a sheet over the page shown. Any appointment opens, also one in a month the calendar
  /// has not loaded.
  static Future<void> appointment(BuildContext context, String appointmentId, {bool leaveSheet = false}) async {
    if (!leaveSheet) return showAppointmentDetails(context, appointmentId);
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    final over = _rootContext(router);
    if (over != null) await showAppointmentDetails(over, appointmentId);
  }

  static bool _wide(BuildContext context) => MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  /// A context that outlives a sheet that has just been closed.
  static BuildContext? _rootContext(GoRouter router) => router.routerDelegate.navigatorKey.currentState?.overlay?.context;

  /// Opens the page of [path] the way a link does: in place of the page shown on a computer, over it on a phone.
  static void open(BuildContext context, String path, {bool leaveSheet = false}) {
    final router = GoRouter.of(context);
    final wide = _wide(context);
    if (leaveSheet) Navigator.of(context).pop();
    wide ? router.go(path) : router.push(path);
  }
}
