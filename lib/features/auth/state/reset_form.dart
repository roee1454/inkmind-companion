import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/account_repository.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import 'submit_state.dart';

final resetFormProvider = NotifierProvider.autoDispose<ResetForm, SubmitState>(ResetForm.new);

class ResetForm extends SubmitNotifier {
  Future<bool> save({required String token, required String password}) => submit(
    checks: {'password': FieldRules.newPassword(password)},
    action: () => ref.read(accountRepositoryProvider).confirmPasswordReset(token: token, password: password),
  );
}
