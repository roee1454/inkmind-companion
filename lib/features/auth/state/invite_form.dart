import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../data/account_repository.dart';
import '../../../core/forms/field_rules.dart';
import '../../../core/forms/submit_state.dart';
import 'biometric_offer.dart';
import 'submit_state.dart';

final inviteFormProvider = NotifierProvider.autoDispose<InviteForm, SubmitState>(InviteForm.new);

/// What opening `/invite?token=` finds out; the screen shows the form, or why the link does not work.
final inviteCheckProvider = FutureProvider.autoDispose.family<InviteCheck, String>(
  (ref, token) => ref.watch(accountRepositoryProvider).verifyInvite(token),
  retry: (_, _) => null, // a failed check shows its own retry button
);

class InviteForm extends SubmitNotifier {
  Future<bool> accept({required String token, required String phone}) => submit(
    checks: {'phone': FieldRules.phone(phone)},
    action: () async {
      final session = await ref.read(accountRepositoryProvider).acceptInvite(token: token, phone: phone.trim());
      ref.read(biometricOfferPendingProvider.notifier).offer();
      await ref.read(sessionProvider.notifier).adopt(session);
    },
  );
}
