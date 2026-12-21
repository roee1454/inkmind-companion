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
Future<bool?> showBiometricOffer(BuildContext context, {required Future<Object?> Function() register}) => showAppSheet<bool>(
  context,
  title: 'כניסה מהירה עם ${biometricName()}?',
  subtitle: 'בפעם הבאה בלי לחכות לקוד במייל.',
  body: const BiometricOfferBody(),
  footer: _OfferActions(register: register),
);

class _OfferActions extends StatefulWidget {
  const _OfferActions({required this.register});

  final Future<Object?> Function() register;

  @override
  State<_OfferActions> createState() => _OfferActionsState();
}

class _OfferActionsState extends State<_OfferActions> {
  bool _busy = false;

  Future<void> _enable() async {
    setState(() => _busy = true);
    try {
      await widget.register();
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      // A closed system dialog leaves the sheet as it was, so the person can try again or choose "not now".
      if (!isPasskeyCancelled(error) && mounted) AppToast.show(context, appErrorFrom(error).message, tone: FeedbackTone.danger);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SheetActions(
    primaryLabel: 'הפעלת ${biometricName()}',
    onPrimary: _busy ? null : _enable,
    secondaryLabel: 'לא עכשיו',
    onSecondary: _busy ? null : () => Navigator.of(context).pop(),
  );
}

/// The picture and the reasons.
class BiometricOfferBody extends StatelessWidget {
  const BiometricOfferBody({super.key});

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
            decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
            child: AppGlyphIcon(AppIcons.fingerprint, size: 44, color: c.textBrand),
          ),
        ),
        const SizedBox(height: Space.lg),
        const _Reason(icon: AppIcons.bolt, text: 'כניסה בנגיעה אחת, בלי קוד במייל'),
        const _Reason(icon: AppIcons.lock, text: 'הזיהוי נשאר במכשיר, אף גורם צד שלישי לא רואה את הפנים שלכם'),
        const SizedBox(height: Space.xs),
        Text(
          'אפשר לכבות בכל רגע בהגדרות, תחת הרשאות.',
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
              decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
              child: AppGlyphIcon(icon, color: c.textBrand),
            ),
            const SizedBox(width: Space.md),
            Expanded(child: Text(text, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
          ],
        ),
      ),
    );
  }
}
