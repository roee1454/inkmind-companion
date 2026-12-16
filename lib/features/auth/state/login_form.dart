import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/passkeys/passkey_platform.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import 'biometric_offer.dart';
import 'submit_state.dart';

final loginFormProvider = NotifierProvider.autoDispose<LoginForm, SubmitState>(LoginForm.new);

class LoginForm extends SubmitNotifier {
  /// Mails the code. Returns the seconds before another can be asked for, or null when it failed.
  Future<int?> requestCode(String email) async {
    int? wait;
    final ok = await submit(
      checks: {'email': FieldRules.email(email)},
      action: () async => wait = await ref.read(authRepositoryProvider).requestCode(_normalized(email)),
    );
    return ok ? wait : null;
  }

  Future<bool> verify({required String email, required String code}) => submit(
    checks: {'code': FieldRules.code(code)},
    action: () => ref.read(sessionProvider.notifier).signInWithCode(email: _normalized(email), code: code.trim()),
  );

  /// Signs in with Face ID, a fingerprint or the screen lock. A closed dialog is not an error to show.
  Future<bool> signInWithPasskey() async {
    final ok = await submit(checks: const {}, action: () => ref.read(sessionProvider.notifier).signInWithPasskey());
    if (!ok && state.error?.code == passkeyCancelled.code) state = const SubmitState();
    if (ok) ref.read(biometricOfferStoreProvider).markSeen();
    return ok;
  }

  static String _normalized(String email) => email.trim().toLowerCase();
}
