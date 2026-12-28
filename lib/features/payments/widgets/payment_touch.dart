import '../../../core/routing/app_links.dart';
import '../../../core/row_actions.dart';
import '../../../ui/ui.dart';
import '../data/payment_models.dart';

/// What staff do with a customer's debt from the list. There is no "paid" here: a debt closes by a payment in the
/// project's money, which a tap opens.
class DebtActions extends RowActions {
  DebtActions(super.context, this.debt, {required this.open});

  final DebtRow debt;
  final void Function() open;

  void chat() => AppLinks.chat(context, debt.conversationId!);
  void customer() => AppLinks.customer(context, debt.customerId);
  void project() => AppLinks.project(context, debt.projectId);

  @override
  List<PullAction> get left => [
    if (debt.conversationId != null) PullAction(label: 'שיחה', icon: AppIcons.chat, onDone: chat),
    PullAction(label: 'לקוח', icon: AppIcons.user, onDone: customer),
  ];

  @override
  List<PullAction> get right => [PullAction(label: 'פרויקט', icon: AppIcons.folder, onDone: project)];

  @override
  List<AppMenuEntry> get menu => [
    AppMenuEntry(label: 'כספי הפרויקט', icon: AppIcons.wallet, onSelected: open),
    AppMenuEntry(label: 'פתיחת הפרויקט', icon: AppIcons.folder, onSelected: project),
    if (debt.conversationId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: chat),
    AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: customer),
  ];
}

/// What staff do with a deposit that was asked for: say that it arrived, or go and ask about it.
class DepositActions extends RowActions {
  DepositActions(super.context, this.deposit, {required this.receive});

  final DepositRow deposit;

  /// Opens the sheet that marks it as paid.
  final void Function() receive;

  void chat() => AppLinks.chat(context, deposit.chatId!);
  void customer() => AppLinks.customer(context, deposit.customerId);
  void appointment() => AppLinks.appointment(context, deposit.appointmentId);

  @override
  List<PullAction> get left => [
    if (deposit.chatId != null) PullAction(label: 'שיחה', icon: AppIcons.chat, onDone: chat),
    PullAction(label: 'לקוח', icon: AppIcons.user, onDone: customer),
  ];

  @override
  List<PullAction> get right => [
    PullAction(label: 'שולמה', icon: AppIcons.check, onDone: receive),
    PullAction(label: 'התור', icon: AppIcons.calendar, onDone: appointment),
  ];

  @override
  List<AppMenuEntry> get menu => [
    AppMenuEntry(label: 'סימון המקדמה כשולמה', icon: AppIcons.check, onSelected: receive),
    AppMenuEntry(label: 'פרטי התור', icon: AppIcons.calendar, onSelected: appointment),
    if (deposit.chatId != null) AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: chat),
    AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: customer),
  ];
}
