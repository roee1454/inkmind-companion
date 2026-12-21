import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/notification_permission.dart';
import '../../../core/platform/pwa_install.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'notification_permission_state.dart';

/// How long after the app opens the offer waits: the user first sees the app, not a question.
const notificationOfferDelay = Duration(seconds: 3);

/// Wraps the signed-in app: once it is on screen, offers (a friendly sheet, then the system dialog) to turn on
/// notifications. Only when it can still be asked, the user did not put it off recently, and nothing else is on
/// screen (the home screen install offer goes first).
class NotificationPermissionGate extends ConsumerStatefulWidget {
  const NotificationPermissionGate({
    super.key,
    required this.child,
    this.delay = notificationOfferDelay,
  });

  final Widget child;
  final Duration delay;

  @override
  ConsumerState<NotificationPermissionGate> createState() =>
      _NotificationPermissionGateState();
}

class _NotificationPermissionGateState
    extends ConsumerState<NotificationPermissionGate> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_schedule());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _schedule() async {
    final status = await ref.read(notificationPermissionProvider.future);
    if (!mounted || status != NotificationPermission.undecided) return;
    if (!ref.read(notificationOfferStoreProvider).canOffer(DateTime.now()))
      return;
    _timer = Timer(widget.delay, _offer);
  }

  Future<void> _offer() async {
    if (!mounted) return;
    // Another sheet or page is open, or the install offer is up: leave it for the next time the app opens.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    if (ref.read(pwaInstallProvider).offer != InstallOffer.none) return;
    if (ref.read(notificationPermissionProvider).value !=
        NotificationPermission.undecided)
      return;

    final result = await showNotificationPrimer(
      context,
      request: ref.read(notificationPermissionProvider.notifier).request,
    );
    if (!mounted) return;
    final store = ref.read(notificationOfferStoreProvider);
    if (result == null) {
      // "Not now", or tapped outside.
      store.deferred(DateTime.now());
    } else if (result == NotificationPermission.granted) {
      AppToast.show(context, 'ההתראות הופעלו', tone: FeedbackTone.success);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The friendly offer shown before the system dialog (which can be answered "no" only once on iOS and the web).
/// Resolves to what the system dialog answered, or null when the user chose "not now" or closed the sheet.
Future<NotificationPermission?> showNotificationPrimer(
  BuildContext context, {
  required Future<NotificationPermission> Function() request,
}) => showAppSheet<NotificationPermission>(
  context,
  title: 'להפעיל התראות?',
  subtitle: 'כדי שלא תפספסו הודעה מלקוח או שינוי בתור.',
  body: const NotificationPrimerBody(),
  footer: _PrimerActions(request: request),
);

class _PrimerActions extends StatefulWidget {
  const _PrimerActions({required this.request});

  final Future<NotificationPermission> Function() request;

  @override
  State<_PrimerActions> createState() => _PrimerActionsState();
}

class _PrimerActionsState extends State<_PrimerActions> {
  bool _busy = false;

  /// No `await` before the request: the tap must still be "current" when the browser or iOS sees the call.
  void _enable() {
    final answer = widget.request();
    setState(() => _busy = true);
    answer.then((result) {
      if (mounted) Navigator.of(context).pop(result);
    });
  }

  @override
  Widget build(BuildContext context) => SheetActions(
    primaryLabel: 'הפעלת התראות',
    onPrimary: _busy ? null : _enable,
    secondaryLabel: 'לא עכשיו',
    onSecondary: _busy ? null : () => Navigator.of(context).pop(),
  );
}

/// The picture and the reasons.
class NotificationPrimerBody extends StatelessWidget {
  const NotificationPrimerBody({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.bgAccentSubtle,
              shape: BoxShape.circle,
            ),
            child: AppGlyphIcon(AppIcons.bell, size: 44, color: c.textBrand),
          ),
        ),
        const SizedBox(height: Space.lg),
        const _Reason(
          icon: AppIcons.chat,
          text: 'הודעות חדשות מלקוחות בוואטסאפ',
        ),
        const _Reason(
          icon: AppIcons.calendar,
          text: 'תורים שנקבעו, שונו או בוטלו',
        ),
        const _Reason(
          icon: AppIcons.alertCircle,
          text: 'עדכונים חשובים על הסטודיו והבוט',
        ),
        const SizedBox(height: Space.xs),
        Text(
          'אפשר לשנות את זה בכל רגע בהגדרות המכשיר.',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _Reason extends StatelessWidget {
  const _Reason({required this.icon, required this.text});

  final AppGlyph icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(
          color: c.bgCanvas,
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(color: c.borderDefault),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.bgAccentSubtle,
                shape: BoxShape.circle,
              ),
              child: AppGlyphIcon(icon, color: c.textBrand),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Text(
                text,
                style: AppText.bodyMedium.copyWith(color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
