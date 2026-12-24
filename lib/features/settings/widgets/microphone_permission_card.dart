import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/microphone_permission.dart';
import '../../../core/platform/notification_permission.dart';
import '../../../ui/ui.dart';
import '../../notifications/permission/notification_permission_state.dart';
import 'permission_line.dart';
import 'permission_row.dart';
import 'settings_line.dart';

const _webTip =
    'באייפון, Safari עשוי לשאול שוב בכל פתיחה של האפליקציה. כדי שלא ישאל: בהגדרות הטלפון בחרו אפליקציות, Safari, מיקרופון, ואז ״אפשר״. '
    'או בדפדפן עצמו: לחצו על aA, בחרו הגדרות אתר, מיקרופון, ״אפשר״.';

/// Whether this device lets the app record voice notes without asking each time. The permission is the device's (or the
/// browser's), so the card reads it, asks once from a button, and otherwise explains where to change it.
class MicrophonePermissionCard extends ConsumerStatefulWidget {
  const MicrophonePermissionCard({super.key});

  @override
  ConsumerState<MicrophonePermissionCard> createState() =>
      _MicrophonePermissionCardState();
}

class _MicrophonePermissionCardState
    extends ConsumerState<MicrophonePermissionCard>
    with WidgetsBindingObserver {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The user may have changed it in the device settings meanwhile.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed)
      ref.read(microphonePermissionProvider.notifier).refresh();
  }

  /// Straight from the tap, no `await` before the request (iOS and browsers require the gesture).
  void _enable() {
    final answer = ref.read(microphonePermissionProvider.notifier).request();
    setState(() => _busy = true);
    answer.then((result) {
      if (!mounted) return;
      setState(() => _busy = false);
      if (result == MicrophonePermission.granted)
        AppToast.show(context, 'המיקרופון מאושר', tone: FeedbackTone.success);
    });
  }

  Future<void> _openSettings() async {
    final opened = await ref
        .read(microphonePermissionProvider.notifier)
        .openSettings();
    if (!opened && mounted) {
      AppToast.show(
        context,
        'פתחו את הגדרות המכשיר ואפשרו מיקרופון לאפליקציה',
        tone: FeedbackTone.info,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(microphonePermissionProvider).value;
    if (status == null) return const SizedBox.shrink();
    final (
      String text,
      ({String label, StatusTone tone}) badge,
    ) = switch (status) {
      MicrophonePermission.granted => (
        'אפשר להקליט הודעות קוליות בלי שהמכשיר ישאל כל פעם.',
        (label: 'מאושר', tone: StatusTone.success),
      ),
      MicrophonePermission.undecided => (
        'נדרש כדי להקליט הודעות קוליות ללקוחות. מאשרים פעם אחת.',
        (label: 'כבוי', tone: StatusTone.warning),
      ),
      MicrophonePermission.blocked => (
        kIsWeb
            ? 'הדפדפן חוסם את המיקרופון לאתר הזה, ולכן אי אפשר להקליט.'
            : 'המיקרופון כבוי לאפליקציה בהגדרות המכשיר.',
        (label: 'חסום', tone: StatusTone.danger),
      ),
      MicrophonePermission.unsupported => (
        'לא נמצא מיקרופון, או שהדפדפן לא מאפשר הקלטה כאן.',
        (label: 'לא נתמך', tone: StatusTone.neutral),
      ),
    };
    if (context.onCard) {
      final blocked = status == MicrophonePermission.blocked;
      return SettingsLine(
        title: 'מיקרופון ואודיו',
        // The browser's own settings are the only way back, and nothing here can open them.
        note: blocked && kIsWeb ? '$text מאפשרים אותו בהגדרות האתר, בסמל המנעול ליד הכתובת.' : text,
        state: permissionState(badge),
        wraps: true,
        control: switch (status) {
          MicrophonePermission.undecided => AppButton(
            label: 'אישור המיקרופון',
            // The filled button of the page is the first thing that is missing.
            style: ref.watch(notificationPermissionProvider).value == NotificationPermission.undecided
                ? AppButtonStyle.secondary
                : AppButtonStyle.primary,
            size: AppButtonSize.small,
            icon: AppIcons.mic,
            loading: _busy,
            onPressed: _enable,
          ),
          MicrophonePermission.blocked when !kIsWeb => AppButton(
            label: 'פתיחת הגדרות המכשיר',
            style: AppButtonStyle.secondary,
            size: AppButtonSize.small,
            icon: AppIcons.settings,
            onPressed: _openSettings,
          ),
          _ => null,
        },
        below: kIsWeb && status != MicrophonePermission.unsupported
            ? const PermissionTip(question: 'שואל שוב ושוב?', answer: _webTip)
            : null,
      );
    }
    return PermissionRow(
      icon: AppIcons.mic,
      title: 'מיקרופון ואודיו',
      text: text,
      phoneText: status == MicrophonePermission.blocked && kIsWeb ? 'מאפשרים בהגדרות האתר של הדפדפן.' : null,
      state: badge,
      help: kIsWeb && status != MicrophonePermission.unsupported ? _webTip : null,
      helpLabel: 'שואל שוב ושוב?',
      children: [
        if (status == MicrophonePermission.undecided)
          AppButton(
            label: 'אישור המיקרופון',
            icon: AppIcons.mic,
            expand: true,
            loading: _busy,
            onPressed: _enable,
          ),
        if (status == MicrophonePermission.blocked && !kIsWeb)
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
