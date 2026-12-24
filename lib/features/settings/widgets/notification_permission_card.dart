import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/notification_permission.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../notifications/permission/notification_permission_state.dart';
import '../../team/state/team_state.dart';
import '../logic/notification_choice_words.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import 'permission_line.dart';
import 'permission_row.dart';
import 'settings_line.dart';
import 'settings_workspace.dart';

/// What the badge on the permission cards and the settings list say for each notification state.
({String label, StatusTone tone})? notificationStatusBadge(NotificationPermission? p) => switch (p) {
  NotificationPermission.granted => (label: 'פעילות', tone: StatusTone.success),
  NotificationPermission.undecided => (label: 'כבויות', tone: StatusTone.warning),
  NotificationPermission.blocked => (label: 'חסומות', tone: StatusTone.danger),
  _ => null,
};

/// Whether this device shows notifications. The permission is the device's (or browser's), so it is read from the device
/// and changed here only by asking for it or by sending the user to the device settings. What the member is told about is
/// theirs on every device, so it has a page of its own, opened from the link at the foot of the card.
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

  /// One line on a computer. A site cannot open the browser's settings, so there it says what to do, step by step.
  Widget _line(NotificationPermission status) => SettingsLine(
    title: 'במכשיר הזה',
    note: switch (status) {
      NotificationPermission.granted => 'הודעות מלקוחות, תורים ועדכונים על הסטודיו',
      NotificationPermission.undecided => 'כדי לראות הודעות ותורים חדשים ברגע שהם מגיעים.',
      NotificationPermission.blocked =>
        kIsWeb ? 'הדפדפן חוסם התראות מהאתר הזה.' : 'ההתראות כבויות לאפליקציה בהגדרות המכשיר. אפשר להפעיל אותן שם.',
      NotificationPermission.installFirst => 'באייפד ובאייפון צריך קודם להתקין את האפליקציה.',
      NotificationPermission.unsupported => 'הדפדפן או המכשיר לא מאפשרים להציג התראות מהאפליקציה.',
    },
    state: status == NotificationPermission.installFirst
        ? null
        : permissionState(notificationStatusBadge(status) ?? (label: 'לא נתמך', tone: StatusTone.neutral)),
    wraps: true,
    control: switch (status) {
      NotificationPermission.undecided => AppButton(
        label: 'הפעלת התראות',
        size: AppButtonSize.small,
        icon: AppIcons.bell,
        loading: _busy,
        onPressed: _enable,
      ),
      NotificationPermission.blocked when !kIsWeb => AppButton(
        label: 'פתיחת הגדרות המכשיר',
        style: AppButtonStyle.secondary,
        size: AppButtonSize.small,
        icon: AppIcons.settings,
        onPressed: _openSettings,
      ),
      _ => null,
    },
    below: switch (status) {
      NotificationPermission.blocked when kIsWeb => const PermissionSteps([
        'לחצו על סמל המנעול ליד הכתובת',
        'בהגדרות האתר אפשרו התראות',
        'חזרו לכאן. המצב מתעדכן לבד.',
      ], more: 'באייפון: בהגדרות הטלפון, תחת התראות.'),
      NotificationPermission.installFirst => const PermissionSteps([
        'ב־Safari לחצו על השיתוף',
        'בחרו ״הוספה למסך הבית״',
        'פתחו את האפליקציה משם',
      ], more: 'נדרש iOS 16.4 ומעלה.'),
      _ => null,
    },
  );

  @override
  Widget build(BuildContext context) {
    final status = widget.status;
    if (context.onCard) return _line(status);
    final (String title, String text) = switch (status) {
      NotificationPermission.granted => (
        'התראות',
        'הודעות חדשות מלקוחות, תורים שנקבעו, שונו או בוטלו ועדכונים על הסטודיו.',
      ),
      NotificationPermission.undecided => ('התראות', 'כדי לראות הודעות ותורים חדשים ברגע שהם מגיעים.'),
      NotificationPermission.blocked => (
        'התראות',
        kIsWeb
            ? 'הדפדפן חוסם התראות מהאתר הזה. אפשר להפעיל אותן בהגדרות האתר (סמל המנעול ליד הכתובת), ובאייפון בהגדרות הטלפון, תחת התראות.'
            : 'ההתראות כבויות לאפליקציה בהגדרות המכשיר. אפשר להפעיל אותן שם.',
      ),
      NotificationPermission.installFirst => (
        'התראות',
        'באייפון צריך קודם להתקין את האפליקציה: ב-Safari לחצו על השיתוף, בחרו ״הוספה למסך הבית״ ופתחו אותה משם. נדרש iOS 16.4 ומעלה.',
      ),
      NotificationPermission.unsupported => ('התראות', 'הדפדפן או המכשיר לא מאפשרים להציג התראות מהאפליקציה.'),
    };
    return PermissionRow(
      icon: AppIcons.bell,
      title: title,
      text: text,
      phoneText: switch (status) {
        NotificationPermission.blocked =>
          kIsWeb ? 'מפעילים בהגדרות האתר, ובאייפון בהגדרות הטלפון תחת ״התראות״.' : null,
        NotificationPermission.installFirst => 'ב־Safari: שיתוף, ״הוספה למסך הבית״, ופתיחה משם.',
        _ => null,
      },
      state: notificationStatusBadge(status) ??
          (context.onPhone && status == NotificationPermission.unsupported ? (label: 'לא נתמך', tone: StatusTone.neutral) : null),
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
        const NotificationChoicesLink(),
      ],
    );
  }
}

/// The way to the member's own choice of notifications, with the choice in a few words.
class NotificationChoicesLink extends ConsumerWidget {
  const NotificationChoicesLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final id = ref.watch(settingsViewerProvider).id;
    final me = id == null ? null : ref.watch(memberProvider(id));
    final choice = me == null
        ? null
        : me.notificationsEnabled
        ? levelShort(me.notificationLevel, mine: true)
        : 'כבוי בכל המכשירים';
    if (context.onCard) {
      return SettingsLine(
        title: 'ניהול התראות',
        note: 'מה מגיע אליי, בכל המכשירים שלי',
        state: choice == null
            ? (ref.watch(teamListProvider).isLoading ? const AppSkeleton(width: 110, height: 14) : null)
            : SettingsLineValue(choice),
        semanticLabel: choice == null ? 'ניהול התראות' : 'ניהול התראות, $choice',
        onTap: () => openSettingsPage(context, SettingsPaths.notificationChoices),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 1, color: c.borderDefault),
        Pressable(
          onTap: () => openSettingsPage(context, SettingsPaths.notificationChoices),
          borderRadius: Radii.sm,
          motion: PressMotion.none,
          semanticLabel: choice == null ? 'ניהול התראות' : 'ניהול התראות, $choice',
          builder: (_, _) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Sizes.controlMd),
            child: Row(
              spacing: Space.sm,
              children: [
                Text('ניהול התראות', style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                // The choice sits against the arrow and gives way first when the row is narrow.
                Expanded(
                  child: Text(
                    choice ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: context.under.copyWith(color: c.textSecondary),
                  ),
                ),
                AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
