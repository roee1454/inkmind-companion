import 'package:material_ui/material_ui.dart';

import '../../../core/row_actions.dart';
import '../../../ui/ui.dart';
import '../data/notification_models.dart';
import '../logic/notification_format.dart';
import '../state/notifications_state.dart';

/// What can be done with a notification from the list.
class NotificationActions extends RowActions {
  NotificationActions(super.context, this.notification, {required this.open});

  final AppNotification notification;
  final VoidCallback open;

  bool get _leads => appRouteForLink(notification.link) != null;
  NotificationListController get _list => app.read(notificationListProvider.notifier);

  Future<void> read() => attempt(() => _list.markRead(notification));

  /// It leaves the list at once and is deleted, for the whole team, only when the way back is over: the server cannot
  /// bring one back.
  void remove() {
    final gone = _list.removeAfter(notification, _undo);
    AppToast.show(page, 'ההתראה נמחקה', duration: _undo, actionLabel: 'ביטול', onAction: () => _list.keep(notification));
    attempt(() => gone);
  }

  static const _undo = Duration(seconds: 5);

  @override
  List<PullAction> get left => [
    if (!notification.read) PullAction(label: 'נקראה', icon: AppIcons.markRead, onDone: read, early: true),
    if (_leads) PullAction(label: 'פתיחה', icon: notification.isWhatsApp ? AppIcons.chat : AppIcons.eye, onDone: open),
  ];

  @override
  List<PullAction> get right => [PullAction(label: 'מחיקה', icon: AppIcons.trash, onDone: remove, leaves: true)];

  @override
  List<AppMenuEntry> get menu => [
    if (_leads) AppMenuEntry(label: notification.isWhatsApp ? 'פתיחת השיחה' : 'פתיחה', icon: notification.isWhatsApp ? AppIcons.chat : AppIcons.eye, onSelected: open),
    if (!notification.read) AppMenuEntry(label: 'סימון כנקראה', icon: AppIcons.markRead, onSelected: read),
    AppMenuEntry(label: 'מחיקה', icon: AppIcons.trash, danger: true, onSelected: remove),
  ];
}
