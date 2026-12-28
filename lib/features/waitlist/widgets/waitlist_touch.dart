import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../core/row_actions.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart' show CalCustomer;
import '../../calendar/modals/calendar_sheet_frame.dart' show showCalSheet;
import '../../calendar/modals/new_appointment_wizard.dart';
import '../../calendar/state/calendar_state.dart' show calendarClockProvider;
import '../../customers/logic/customer_format.dart' show phoneDisplay;
import '../data/waitlist_models.dart';
import '../state/waitlist_state.dart';

String waitlistName(WaitlistEntry e) => e.customerName ?? 'לקוח ללא שם';

/// Asks before a person is taken off the list.
Future<bool> confirmLeaveWaitlist(BuildContext context, WaitlistEntry e) async =>
    await showAppDialog(
      context,
      title: 'להוציא את ${waitlistName(e)} מהרשימה?',
      body: e.offered ? 'לא תישלח על כך הודעה ללקוח. המקום שהוצע יעבור לבא בתור.' : 'לא תישלח על כך הודעה ללקוח.',
      confirmLabel: 'הוצאה',
      cancelLabel: 'ביטול',
      destructive: true,
    ) ==
    true;

/// What staff do with a person in line: find them a place, or take them off the list.
class WaitlistActions extends RowActions {
  WaitlistActions(super.context, this.entry, {required this.open});

  final WaitlistEntry entry;
  final VoidCallback open;

  void chat() => AppLinks.chat(context, entry.conversationId!);
  void customer() => AppLinks.customer(context, entry.customerId);

  /// A new appointment on the day they wait for, with their artist.
  void book() {
    final now = app.read(calendarClockProvider)(), wanted = entry.wantedStart;
    showCalSheet<void>(
      context,
      NewAppointmentSheet(
        day: wanted == null || wanted.isBefore(now) ? now : wanted,
        staffId: entry.artistId,
        customer: CalCustomer(id: entry.customerId, name: waitlistName(entry), phone: entry.customerPhone ?? ''),
      ),
    );
  }

  Future<void> remove() async {
    if (!await confirmLeaveWaitlist(context, entry)) return;
    final list = app.read(waitlistProvider.notifier);
    // Somebody else may have taken them off, or given them the place, meanwhile: then the list shows what is true now.
    if (!await attempt(() => list.remove(entry.id), done: '${waitlistName(entry)} כבר לא ברשימת ההמתנה')) await list.refresh();
  }

  @override
  List<PullAction> get left => [
    if (entry.conversationId != null) PullAction(label: 'שיחה', icon: AppIcons.chat, onDone: chat),
    PullAction(label: 'לקוח', icon: AppIcons.user, onDone: customer),
  ];

  @override
  List<PullAction> get right => [
    PullAction(label: 'תור', icon: AppIcons.calendar, onDone: book),
    PullAction(label: 'הוצאה', icon: AppIcons.close, onDone: remove),
  ];

  @override
  List<AppMenuEntry> get menu => [
    AppMenuEntry(label: 'פתיחה', icon: AppIcons.clock, onSelected: open),
    AppMenuEntry(label: 'קביעת תור', icon: AppIcons.calendar, onSelected: book),
    if (entry.conversationId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: chat),
    AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: customer),
    if (entry.customerPhone != null)
      AppMenuEntry(label: 'העתקת הטלפון', icon: AppIcons.copy, onSelected: () => copyText(context, phoneDisplay(entry.customerPhone!), done: 'הטלפון הועתק')),
    AppMenuEntry(label: 'הוצאה מהרשימה', icon: AppIcons.close, danger: true, onSelected: remove),
  ];
}
