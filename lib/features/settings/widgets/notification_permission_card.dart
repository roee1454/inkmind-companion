import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/notification_permission.dart';
import '../../../ui/ui.dart';
import '../../notifications/permission/notification_permission_state.dart';
import 'permission_card.dart';

/// What the badge on the permission cards and the settings list say for each notification state.
({String label, StatusTone tone})? notificationStatusBadge(NotificationPermission? p) => switch (p) {
  NotificationPermission.granted => (label: 'פעילות', tone: StatusTone.success),
  NotificationPermission.undecided => (label: 'כבויות', tone: StatusTone.warning),
  NotificationPermission.blocked => (label: 'חסומות', tone: StatusTone.danger),
  _ => null,
};

/// Whether this device shows notifications. The permission is the device's (or browser's), so it is read from the device
/// and changed here only by asking for it or by sending the user to the device settings; the server keeps no
/// per-category choices, so there are no toggles.
class NotificationPermissionCard extends ConsumerStatefulWidget {
  const NotificationPermissionCard({super.key, required this.status});

  final NotificationPermission status;

  @override
  ConsumerState<NotificationPermissionCard> createState() => _NotificationPermissionCardState();
}

class _NotificationPermissionCardState extends ConsumerState<NotificationPermissionCard> {
  bool _busy = false;

  /// Straight from the tap, no `await` before the request (iOS and browsers require the gesture).
  void _enable() {
    final answer = ref.read(notificationPermissionProvider.notifier).request();
    setState(() => _busy = true);
    answer.then((result) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (result == NotificationPermission.granted) AppToast.show(context, 'ההתראות הופעלו', tone: FeedbackTone.success);
    });
  }

  Future<void> _openSettings() async {
    final opened = await ref.read(notificationPermissionProvider.notifier).openSettings();
    if (!opened && mounted) {
      AppToast.show(context, 'פתחו את הגדרות המכשיר והפעילו התראות לאפליקציה', tone: FeedbackTone.info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.status;
    final (String title, String text) = switch (status) {
      NotificationPermission.granted => (
        'התראות',
        'פעילות במכשיר הזה: הודעות חדשות מלקוחות, תורים שנקבעו, שונו או בוטלו ועדכונים על הסטודיו. ההרשאה נקבעת לכל מכשיר ודפדפן בנפרד.',
      ),
      NotificationPermission.undecided => ('התראות', 'הפעילו כדי לראות הודעות ותורים חדשים ברגע שהם מגיעים. ההרשאה נקבעת לכל מכשיר ודפדפן בנפרד.'),
      NotificationPermission.blocked => (
        'התראות',
        kIsWeb
            ? 'הדפדפן חוסם התראות מהאתר הזה. אפשר להפעיל אותן בהגדרות האתר (סמל המנעול ליד הכתובת), ובאייפון בהגדרות ← התראות.'
            : 'ההתראות כבויות לאפליקציה בהגדרות המכשיר. אפשר להפעיל אותן שם.',
      ),
      NotificationPermission.installFirst => (
        'התראות',
        'כדי לקבל התראות באייפון צריך להתקין את האפליקציה: ב-Safari לחצו על כפתור השיתוף ובחרו ״הוספה למסך הבית״, ופתחו את האפליקציה משם. נדרש iOS 16.4 ומעלה.',
      ),
      NotificationPermission.unsupported => ('התראות', 'הדפדפן או המכשיר לא מאפשרים להציג התראות מהאפליקציה.'),
    };
    return PermissionCard(
      icon: AppIcons.bell,
      title: title,
      text: text,
      badge: notificationStatusBadge(status),
      children: [
        if (status == NotificationPermission.undecided)
          AppButton(label: 'הפעלת התראות', icon: AppIcons.bell, expand: true, loading: _busy, onPressed: _enable),
        if (status == NotificationPermission.blocked && !kIsWeb)
          AppButton(
            label: 'פתיחת הגדרות המכשיר',
            style: AppButtonStyle.secondary,
            icon: AppIcons.settings,
            expand: true,
            onPressed: _openSettings,
          ),
      ],
    );
  }
}
