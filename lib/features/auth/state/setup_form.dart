import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/studio/studio_repository.dart';
import '../data/account_repository.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import 'submit_state.dart';

final setupFormProvider = NotifierProvider.autoDispose<SetupForm, SubmitState>(SetupForm.new);

class SetupForm extends SubmitNotifier {
  /// Creates the first owner, signs in, and names the studio. A failure naming it does not undo the account:
  /// onboarding asks for the name again.
  Future<bool> create({
    required String studioName,
    required String name,
    required String email,
    required String phone,
    required String password,
  }) => submit(
    checks: {
      'studioName': FieldRules.studioName(studioName),
      'name': FieldRules.name(name),
      'email': FieldRules.email(email),
      'phone': FieldRules.phone(phone),
      'password': FieldRules.newPassword(password),
    },
    action: () async {
      final accounts = ref.read(accountRepositoryProvider);
      final session = await accounts.bootstrap(name: name.trim(), email: email.trim().toLowerCase(), phone: phone.trim(), password: password);
      await ref.read(sessionProvider.notifier).adopt(session);
      try {
        await ref.read(studioRepositoryProvider).nameStudio(studioName.trim());
      } on AppError {
        // Signed in already; the wizard collects the studio name if it is still missing.
      }
    },
  );
}
