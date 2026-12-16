import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/studio/studio_repository.dart';
import '../data/account_repository.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import 'biometric_offer.dart';
import 'submit_state.dart';

final setupFormProvider = NotifierProvider.autoDispose<SetupForm, SubmitState>(SetupForm.new);

class SetupForm extends SubmitNotifier {
  static Map<String, String?> _detailChecks(String studioName, String name, String email, String phone) => {
    'studioName': FieldRules.studioName(studioName),
    'name': FieldRules.name(name),
    'email': FieldRules.email(email),
    'phone': FieldRules.phone(phone),
  };

  /// Checks the details and mails a code to the address. Returns the seconds before another can be asked for, or
  /// null when it failed.
  Future<int?> sendCode({required String studioName, required String name, required String email, required String phone}) async {
    int? wait;
    final ok = await submit(
      checks: _detailChecks(studioName, name, email, phone),
      action: () async => wait = await ref.read(accountRepositoryProvider).requestBootstrapCode(email.trim().toLowerCase()),
    );
    return ok ? wait : null;
  }

  /// Asks for another code for the same address.
  Future<int?> resendCode(String email) async {
    int? wait;
    final ok = await submit(
      checks: {'email': FieldRules.email(email)},
      action: () async => wait = await ref.read(accountRepositoryProvider).requestBootstrapCode(email.trim().toLowerCase()),
    );
    return ok ? wait : null;
  }

  /// Creates the first owner once the code proves the address, signs in, and names the studio. A failure naming
  /// it does not undo the account: onboarding asks for the name again.
  Future<bool> create({
    required String studioName,
    required String name,
    required String email,
    required String phone,
    required String code,
  }) => submit(
    checks: {..._detailChecks(studioName, name, email, phone), 'code': FieldRules.code(code)},
    action: () async {
      final accounts = ref.read(accountRepositoryProvider);
      final session = await accounts.bootstrap(name: name.trim(), email: email.trim().toLowerCase(), phone: phone.trim(), code: code.trim());
      ref.read(biometricOfferPendingProvider.notifier).offer();
      await ref.read(sessionProvider.notifier).adopt(session);
      try {
        await ref.read(studioRepositoryProvider).nameStudio(studioName.trim());
      } on AppError {
        // Signed in already; the wizard collects the studio name if it is still missing.
      }
    },
  );
}
