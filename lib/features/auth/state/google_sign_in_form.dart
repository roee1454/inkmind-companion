import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/google/google_sign_in_errors.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/forms/submit_state.dart';
import 'submit_state.dart';

final googleSignInFormProvider = NotifierProvider.autoDispose<GoogleSignInForm, SubmitState>(GoogleSignInForm.new);

/// The "Sign in with Google" button of the login, setup and invite screens.
class GoogleSignInForm extends SubmitNotifier {
  /// A closed Google page is not an error to show.
  Future<bool> signIn({String? returnPath}) async {
    final ok = await submit(checks: const {}, action: () => ref.read(sessionProvider.notifier).signInWithGoogle(returnPath: returnPath));
    if (!ok && state.error?.code == googleCancelled.code) state = const SubmitState();
    return ok;
  }
}

/// A failure the web app brought back from Google: the `/auth/google` page sets it, the login page shows it.
final googleReturnErrorProvider = NotifierProvider<GoogleReturnError, AppError?>(GoogleReturnError.new);

class GoogleReturnError extends Notifier<AppError?> {
  @override
  AppError? build() => null;

  void show(AppError? error) => state = error;
}

/// The last failed try with Google on this page, from the button or from the return link.
AppError? watchGoogleFailure(WidgetRef ref) => ref.watch(googleSignInFormProvider).error ?? ref.watch(googleReturnErrorProvider);
