import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/passkeys/passkey_service.dart';
import '../../../core/auth/session.dart';
import '../../settings/widgets/biometric_permission_card.dart' show biometricName;
import '../../../core/auth/session_controller.dart';
import '../../../ui/ui.dart';
import '../state/google_sign_in_form.dart';
import '../state/login_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/mock_preset_picker.dart';

/// Google first, then the device's passkey. There is no emailed code any more (docs/runbooks/restore-email-code-sign-in.md
/// in the server repository says how to bring it back).
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(loginFormProvider);
    final notifier = ref.read(loginFormProvider.notifier);
    final session = ref.watch(sessionProvider);
    final google = ref.watch(googleSignInFormProvider);
    final googleError = ref.watch(googleReturnErrorProvider);
    final anyBusy = form.submitting || google.submitting;
    final banner = form.error?.message ?? google.error?.message ?? googleError;
    final expired = session is SignedOut && session.expired;

    return AuthScaffold(
      title: 'התחברות',
      subtitle: 'ברוכים השבים. מתחברים עם חשבון Google של הסטודיו.',
      fields: [
        if (banner != null)
          AppBanner(message: banner, tone: FeedbackTone.danger)
        else if (expired)
          const AppBanner(message: 'ההתחברות פגה. יש להתחבר מחדש.'),
      ],
      actions: [
        GoogleSignInButton(
          loading: google.submitting,
          onPressed: anyBusy
              ? null
              : () {
                  ref.read(googleReturnErrorProvider.notifier).show(null);
                  ref.read(googleSignInFormProvider.notifier).signIn();
                },
        ),
        if (ref.watch(passkeySupportedProvider).value == true)
          AppButton(
            label: 'כניסה עם ${biometricName()}',
            icon: AppIcons.fingerprint,
            style: AppButtonStyle.secondary,
            expand: true,
            onPressed: anyBusy ? null : notifier.signInWithPasskey,
          ),
        const MockPresetPicker(),
      ],
    );
  }
}
