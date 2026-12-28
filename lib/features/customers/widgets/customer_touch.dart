import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../core/row_actions.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart' show CalCustomer;
import '../../calendar/modals/calendar_sheet_frame.dart' show showCalSheet;
import '../../calendar/modals/new_appointment_wizard.dart';
import '../../calendar/state/calendar_state.dart' show calendarClockProvider;
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import '../modals/blacklist_modals.dart';
import '../modals/customer_modals.dart';

/// What staff do with a customer from the list, without opening the card.
class CustomerActions extends RowActions {
  CustomerActions(super.context, this.customer, {required this.open});

  final Customer customer;
  final VoidCallback open;

  void chat() => AppLinks.chat(context, customer.chatId!);
  void edit() => showCustomerFormSheet(context, customer: customer);
  void book() => showCalSheet<void>(
    context,
    NewAppointmentSheet(day: app.read(calendarClockProvider)(), customer: CalCustomer(id: customer.id, name: customer.displayName, phone: customer.phone)),
  );

  @override
  List<PullAction> get left => [
    if (customer.chatId != null) PullAction(label: 'שיחה', icon: AppIcons.chat, onDone: chat),
    PullAction(label: 'עריכה', icon: AppIcons.edit, onDone: edit),
  ];

  @override
  List<PullAction> get right => [PullAction(label: 'תור', icon: AppIcons.calendar, onDone: book)];

  @override
  List<AppMenuEntry> get menu => [
    AppMenuEntry(label: 'פתיחת הכרטיס', icon: AppIcons.user, onSelected: open),
    if (customer.chatId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: chat),
    AppMenuEntry(label: 'קביעת תור', icon: AppIcons.calendar, onSelected: book),
    AppMenuEntry(label: 'עריכה', icon: AppIcons.edit, onSelected: edit),
    AppMenuEntry(label: 'העתקת הטלפון', icon: AppIcons.copy, onSelected: () => copyText(context, phoneDisplay(customer.phone), done: 'הטלפון הועתק')),
    if (customer.blacklist == null)
      AppMenuEntry(label: 'סימון כלקוח מושחר', icon: AppIcons.warning, danger: true, onSelected: () => showBlacklistSheet(context, customerId: customer.id))
    else
      AppMenuEntry(
        label: 'הסרה מרשימת המושחרים',
        icon: AppIcons.warning,
        onSelected: () => confirmUnblacklist(context, customerId: customer.id, customerName: customer.displayName),
      ),
  ];
}
