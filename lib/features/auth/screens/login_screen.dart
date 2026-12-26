import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/google/google_sign_in_errors.dart';
import '../../../core/auth/passkeys/passkey_service.dart';
import '../../../core/auth/session.dart';
import '../../settings/widgets/biometric_permission_card.dart' show biometricName;
import '../../../core/auth/session_controller.dart';
import '../../../core/routing/route_guard.dart' show fromParam;
import '../../../ui/ui.dart';
import '../state/google_sign_in_form.dart';
import '../state/last_member.dart';
import '../state/login_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/mock_preset_picker.dart';

/// Google, or the device's passkey. There is no emailed code any more (docs/runbooks/restore-email-code-sign-in.md
/// in the server repository says how to bring it back).
///
/// The page says one thing at a time: a refusal of the chosen account takes the place of the greeting and offers
/// another account; a session that ended says so in the greeting; only a failure that is nobody's choice (no network,
/// a passkey the server did not accept) is a banner. On a device that has turned the passkey on it is the main
/// button; elsewhere it is a quiet link under Google, for a passkey the phone got from another device.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(loginFormProvider);
    final notifier = ref.read(loginFormProvider.notifier);
    final session = ref.watch(sessionProvider);
    final google = ref.watch(googleSignInFormProvider);
    final anyBusy = form.submitting || google.submitting;
    final googleError = watchGoogleFailure(ref);
    final problem = googleError == null ? null : googleAccountProblem(googleError);
    final banner = form.error?.message ?? (problem == null ? googleError?.message : null);
    final expired = session is SignedOut && session.expired;
    final name = ref.watch(lastMemberStoreProvider).firstName;
    final passkey = ref.watch(passkeySupportedProvider).value == true;
    final passkeyHere = passkey && ref.watch(passkeyDeviceStoreProvider).credentialId != null;

    final (String title, String subtitle) = switch ((problem, expired, name)) {
      (final problem?, _, _) => (problem.title, problem.body),
      (_, true, final name?) => ('היי $name, עבר זמן', context.onPhone ? 'צריך להיכנס שוב.' : 'מטעמי אבטחה צריך להיכנס שוב. תמשיכו מאותו מקום.'),
      (_, true, _) => ('צריך להיכנס שוב', context.explain('עבר זמן מאז הכניסה האחרונה. תמשיכו מאותו מקום.') ?? ''),
      (_, _, final name?) => ('היי $name', context.explain('נכנסים שוב לסטודיו.') ?? ''),
      _ => ('כניסה לסטודיו', context.explain('עם חשבון Google שהוזמן לצוות.') ?? ''),
    };

    void signInWithGoogle() {
      ref.read(googleReturnErrorProvider.notifier).show(null);
      ref.read(googleSignInFormProvider.notifier).signIn(returnPath: GoRouterState.of(context).uri.queryParameters[fromParam]);
    }

    final googleButton = GoogleSignInButton(
      label: problem == null ? 'התחברות עם Google' : 'כניסה עם חשבון אחר',
      loading: google.submitting,
      onPressed: anyBusy ? null : signInWithGoogle,
    );
    final passkeyLabel = 'כניסה עם ${biometricName()}';
    return AuthScaffold(
      title: title,
      subtitle: subtitle,
      fields: [if (banner != null) AppBanner(message: banner, tone: FeedbackTone.danger)],
      actions: [
        if (passkeyHere && problem == null)
          AppButton(
            label: passkeyLabel,
            icon: AppIcons.fingerprint,
            expand: true,
            loading: form.submitting,
            onPressed: anyBusy ? null : notifier.signInWithPasskey,
          ),
        googleButton,
        if (passkey && !(passkeyHere && problem == null))
          AppButton(
            label: passkeyLabel,
            icon: AppIcons.fingerprint,
            style: AppButtonStyle.tertiary,
            expand: true,
            loading: form.submitting,
            onPressed: anyBusy ? null : notifier.signInWithPasskey,
          ),
        const MockPresetPicker(),
      ],
    );
  }
}
