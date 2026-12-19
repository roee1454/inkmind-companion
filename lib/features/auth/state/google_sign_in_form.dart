import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/google/google_sign_in_errors.dart';
import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import '../data/account_repository.dart';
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

final completeProfileFormProvider = NotifierProvider.autoDispose<CompleteProfileForm, SubmitState>(CompleteProfileForm.new);

/// The name and phone every member gives after a first Google sign-in. Both are required; nothing is taken from Google.
class CompleteProfileForm extends SubmitNotifier {
  Future<bool> save({required SessionStaff staff, required String name, required String phone}) => submit(
    checks: {'name': FieldRules.name(name), 'phone': FieldRules.phone(phone)},
    action: () async {
      final updated = await ref.read(accountRepositoryProvider).completeProfile(staffId: staff.id, name: name.trim(), phone: phone.trim());
      ref.read(sessionProvider.notifier).updateStaff(staff.copyWith(name: updated.name, phone: updated.phone));
    },
  );
}
