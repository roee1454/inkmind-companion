import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/passkeys/passkey_service.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/biometric_permission_card.dart' show biometricName;
import '../state/biometric_offer.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/status_icon.dart';

/// Shown once, after a member's first sign-in: turn on Face ID or a fingerprint for the next time. Skipping is one tap, and
/// the same switch stays in the settings under "הרשאות".
class BiometricOfferScreen extends ConsumerWidget {
  const BiometricOfferScreen({super.key});

  Future<void> _enable(WidgetRef ref) async {
    final ok = await ref.read(biometricOfferFormProvider.notifier).enable();
    if (ok) ref.read(biometricOfferPendingProvider.notifier).done();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supported = ref.watch(passkeySupportedProvider);
    // A device that cannot do it has nothing to offer: move on without showing a page.
    if (supported.value == false) {
      Future.microtask(() => ref.read(biometricOfferPendingProvider.notifier).done());
    }
    final form = ref.watch(biometricOfferFormProvider);
    final name = biometricName();
    final busy = form.submitting;
    return AuthScaffold(
      title: 'כניסה מהירה עם $name',
      subtitle: context.explain('בפעם הבאה נכנסים בלי Google. הזיהוי נשאר אצלכם במכשיר.') ?? '',
      status: StatusIconTone.accent,
      statusIcon: AppIcons.fingerprint,
      fields: [if (form.error != null) AppBanner(message: form.error!.message, tone: FeedbackTone.danger)],
      actions: [
        AppButton(
          label: 'הפעלת $name',
          expand: true,
          loading: busy,
          onPressed: busy || supported.value != true ? null : () => _enable(ref),
        ),
        AppButton(
          label: 'לא עכשיו',
          style: AppButtonStyle.tertiary,
          expand: true,
          onPressed: busy ? null : ref.read(biometricOfferPendingProvider.notifier).done,
        ),
        Text(
          'אפשר לכבות בהגדרות, תחת הרשאות.',
          textAlign: TextAlign.center,
          style: context.under.copyWith(color: context.colors.textSecondary),
        ),
      ],
    );
  }
}
