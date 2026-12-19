import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/google/google_sign_in_errors.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/forms/submit_state.dart';
import 'submit_state.dart';

final googleSignInFormProvider = NotifierProvider.autoDispose<GoogleSignInForm, SubmitState>(GoogleSignInForm.new);

/// The "Sign in with Google" button of the login, setup and invite screens.
class GoogleSignInForm extends SubmitNotifier {
  /// A closed Google page is not an error to show.
  Future<bool> signIn() async {
    final ok = await submit(checks: const {}, action: () => ref.read(sessionProvider.notifier).signInWithGoogle());
    if (!ok && state.error?.code == googleCancelled.code) state = const SubmitState();
    return ok;
  }
}

/// A failure the web app brought back from Google: the `/auth/google` page sets it, the login page shows it.
final googleReturnErrorProvider = NotifierProvider<GoogleReturnError, String?>(GoogleReturnError.new);

class GoogleReturnError extends Notifier<String?> {
  @override
  String? build() => null;

  void show(String? message) => state = message;
}
