import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import 'submit_state.dart';

final loginFormProvider = NotifierProvider.autoDispose<LoginForm, SubmitState>(LoginForm.new);

class LoginForm extends SubmitNotifier {
  Future<bool> login({required String email, required String password}) => submit(
    checks: {'email': FieldRules.email(email), 'password': FieldRules.loginPassword(password)},
    action: () => ref.read(sessionProvider.notifier).login(email: email.trim().toLowerCase(), password: password),
  );
}
