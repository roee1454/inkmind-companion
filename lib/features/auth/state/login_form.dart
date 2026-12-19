import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/passkeys/passkey_platform.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/forms/submit_state.dart';
import 'biometric_offer.dart';
import 'submit_state.dart';

final loginFormProvider = NotifierProvider.autoDispose<LoginForm, SubmitState>(LoginForm.new);

class LoginForm extends SubmitNotifier {
  /// Signs in with Face ID, a fingerprint or the screen lock. A closed dialog is not an error to show.
  Future<bool> signInWithPasskey() async {
    final ok = await submit(checks: const {}, action: () => ref.read(sessionProvider.notifier).signInWithPasskey());
    if (!ok && state.error?.code == passkeyCancelled.code) state = const SubmitState();
    if (ok) ref.read(biometricOfferStoreProvider).markSeen();
    return ok;
  }
}
