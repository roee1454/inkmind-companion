import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/passkeys/passkey_service.dart';
import '../../../core/api/problem_mapper.dart';
import '../../../core/platform/pwa_install.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/biometric_permission_card.dart' show biometricName;
import '../state/biometric_offer.dart';

/// How long after the app opens the offer waits. Longer than the notification offer, so that one goes first.
const biometricOfferDelay = Duration(seconds: 6);

/// Wraps the signed-in app: once it is on screen, offers Face ID or a fingerprint in a sheet, once per device. Not when the
/// device cannot do it, when it was offered or enabled already, or when another sheet is open (the next app open tries again).
class BiometricOfferGate extends ConsumerStatefulWidget {
  const BiometricOfferGate({super.key, required this.child, this.delay = biometricOfferDelay});

  final Widget child;
  final Duration delay;

  @override
  ConsumerState<BiometricOfferGate> createState() => _BiometricOfferGateState();
}

class _BiometricOfferGateState extends ConsumerState<BiometricOfferGate> {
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
    if (ref.read(biometricOfferStoreProvider).seen) return;
    final supported = await ref.read(passkeySupportedProvider.future);
    if (!mounted || !supported) return;
    _timer = Timer(widget.delay, _offer);
  }

  Future<void> _offer() async {
    if (!mounted) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    if (ref.read(pwaInstallProvider).offer != InstallOffer.none) return;
    final store = ref.read(biometricOfferStoreProvider);
    if (store.seen) return;
    final enabled = await showBiometricOffer(context, register: ref.read(passkeyServiceProvider).register);
    store.markSeen();
    if (enabled == true && mounted) AppToast.show(context, 'הכניסה עם ${biometricName()} הופעלה', tone: FeedbackTone.success);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The offer sheet. Resolves to true when the passkey was created, null when the person chose "not now" or closed it.
Future<bool?> showBiometricOffer(BuildContext context, {required Future<Object?> Function() register}) => showAdaptiveSheet<bool>(
  context: context,
  dialogWidth: kSmallDialogWidth,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: sheetConstraints(context),
  builder: (_) => _OfferSheet(register: register),
);

class _OfferSheet extends StatefulWidget {
  const _OfferSheet({required this.register});

  final Future<Object?> Function() register;

  @override
  State<_OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends State<_OfferSheet> {
  bool _busy = false;

  /// Why it failed, in the dialog itself; a phone says it in a toast.
  String? _problem;

  Future<void> _enable() async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await widget.register();
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      // A closed system dialog leaves the sheet as it was, so the person can try again or choose "not now".
      final problem = isPasskeyCancelled(error) ? null : appErrorFrom(error).message;
      final desk = context.onDesk;
      if (problem != null && !desk) AppToast.show(context, problem, tone: FeedbackTone.danger);
      setState(() {
        _busy = false;
        _problem = desk ? problem : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AppSheetFrame(
    title: 'כניסה מהירה עם ${biometricName()}?',
    subtitle: context.explain('בפעם הבאה נכנסים בלי Google.'),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_problem != null) ...[AppBanner(message: _problem!, tone: FeedbackTone.danger), const SizedBox(height: Space.sm)],
        const BiometricOfferBody(),
      ],
    ),
    footer: SheetActions(
      primaryLabel: 'הפעלת ${biometricName()}',
      onPrimary: _busy ? null : _enable,
      loading: _busy && context.onDesk,
      secondaryLabel: 'לא עכשיו',
      onSecondary: _busy ? null : () => Navigator.of(context).pop(),
    ),
  );
}

/// The picture and the reasons.
class BiometricOfferBody extends StatelessWidget {
  const BiometricOfferBody({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OfferSign(icon: AppIcons.fingerprint),
      OfferLine(icon: AppIcons.bolt, text: 'כניסה בנגיעה אחת, בלי לעבור דרך Google'),
      OfferLine(icon: AppIcons.lock, text: 'הזיהוי נשאר אצלכם במכשיר'),
      SizedBox(height: Space.xs),
      OfferNote('אפשר לכבות בכל רגע בהגדרות, תחת הרשאות.'),
    ],
  );
}
