import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/notification_models.dart';
import '../logic/notification_format.dart';
import '../state/notifications_state.dart';

enum NotificationAction { open, markRead, delete }

/// What can be done with one notification. The chosen action, or null when the sheet was dismissed.
Future<NotificationAction?> showNotificationActions(
  BuildContext context,
  AppNotification n,
) => showAppOptionsSheet<NotificationAction>(
  context,
  title: n.title,
  options: [
    if (appRouteForLink(n.link) != null)
      AppOption(
        NotificationAction.open,
        n.isWhatsApp ? 'פתיחת השיחה' : 'פתיחה',
        icon: AppIcons.forward(context),
      ),
    if (!n.read)
      const AppOption(
        NotificationAction.markRead,
        'סימון כנקראה',
        icon: AppIcons.check,
      ),
    const AppOption(NotificationAction.delete, 'מחיקה', icon: AppIcons.trash),
  ],
);

/// "Delete everything" is for the whole team and cannot be undone, so it asks first.
Future<bool> confirmDeleteAll(BuildContext context, NotificationTab tab) async {
  final what = switch (tab) {
    NotificationTab.all => 'כל ההתראות',
    NotificationTab.whatsapp => 'כל התראות הוואטסאפ',
    NotificationTab.system => 'כל התראות המערכת',
  };
  return await showAppDialog(
        context,
        title: 'למחוק $what?',
        body: 'ההתראות יימחקו לכל הצוות, כולל אלו שעדיין לא נטענו. אי אפשר לשחזר אותן.',
        confirmLabel: 'מחיקה',
        cancelLabel: 'ביטול',
        destructive: true,
      ) ??
      false;
}
