import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/account_repository.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import 'submit_state.dart';

final forgotFormProvider = NotifierProvider.autoDispose<ForgotForm, SubmitState>(ForgotForm.new);

class ForgotForm extends SubmitNotifier {
  Future<bool> request(String email) => submit(
    checks: {'email': FieldRules.email(email)},
    action: () => ref.read(accountRepositoryProvider).requestPasswordReset(email.trim().toLowerCase()),
  );
}
