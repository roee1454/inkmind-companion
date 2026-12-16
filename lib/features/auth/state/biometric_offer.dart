import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme_mode.dart' show themePrefsProvider;
import '../../../core/auth/passkeys/passkey_platform.dart';
import '../../../core/auth/passkeys/passkey_service.dart';
import 'submit_state.dart';
import '../../../core/forms/submit_state.dart';

/// Set on this device when the member answers "not now" to the offer, so signing in with the mail code stops asking.
const biometricOfferDismissedKey = 'biometric_offer_dismissed';

/// True right after a member's first sign-in (the owner creating the studio, a team member accepting an invitation) and after a
/// mail-code sign-in by a member with no passkey who has not declined here: the router then shows the page that offers Face ID
/// or a fingerprint, before anything else.
final biometricOfferPendingProvider = NotifierProvider<BiometricOfferPending, bool>(BiometricOfferPending.new);

class BiometricOfferPending extends Notifier<bool> {
  @override
  bool build() => false;

  /// Called before the new session is adopted, so the router sees it in the same step.
  void offer() => state = true;

  void done() => state = false;

  /// "Not now": closes the offer and remembers it on this device.
  void decline() {
    ref.read(themePrefsProvider)?.setBool(biometricOfferDismissedKey, true);
    state = false;
  }
}

final biometricOfferFormProvider = NotifierProvider.autoDispose<BiometricOfferForm, SubmitState>(BiometricOfferForm.new);

class BiometricOfferForm extends SubmitNotifier {
  /// Creates the passkey on this device. A closed dialog is not a failure and leaves the page as it was.
  Future<bool> enable() async {
    final ok = await submit(checks: const {}, action: () async => ref.read(passkeyServiceProvider).register());
    if (!ok && state.error?.code == passkeyCancelled.code) state = const SubmitState();
    return ok;
  }
}
