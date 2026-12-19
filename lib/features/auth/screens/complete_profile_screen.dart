import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../ui/ui.dart';
import '../state/google_sign_in_form.dart';
import '../widgets/auth_scaffold.dart';

/// After a first Google sign-in: the full name and phone, both required, before anything else. The name is never
/// taken from Google; an invitee sees the name the admin typed, the first owner an empty field.
class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  late final SessionStaff? _staff = switch (ref.read(sessionProvider)) {
    SignedIn(:final staff) => staff,
    _ => null,
  };
  late final _name = TextEditingController(text: _staff?.name ?? '');
  late final _phone = TextEditingController(text: _staff?.phone ?? '');

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final staff = _staff;
    if (staff == null) return;
    // The router moves on once the session has both.
    await ref.read(completeProfileFormProvider.notifier).save(staff: staff, name: _name.text, phone: _phone.text);
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(completeProfileFormProvider);
    final notifier = ref.read(completeProfileFormProvider.notifier);
    final busy = form.submitting;
    final error = form.error;
    return AuthScaffold(
      title: 'עוד כמה פרטים',
      subtitle: 'השם והטלפון מוצגים לצוות, כדי שיוכלו ליצור קשר. שני השדות חובה.',
      fields: [
        if (error != null) AppBanner(message: error.message, tone: FeedbackTone.danger),
        AppTextField(
          label: 'שם מלא',
          controller: _name,
          enabled: !busy,
          errorText: form.fieldErrors['name'],
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          onChanged: (_) => notifier.clearField('name'),
        ),
        AppTextField(
          label: 'טלפון',
          hint: '050-1234567',
          controller: _phone,
          enabled: !busy,
          ltr: true,
          keyboardType: TextInputType.phone,
          errorText: form.fieldErrors['phone'],
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumber],
          onChanged: (_) => notifier.clearField('phone'),
          onSubmitted: (_) => busy ? null : _save(),
        ),
      ],
      actions: [AppButton(label: busy ? 'שומרים…' : 'המשך', expand: true, loading: busy, onPressed: busy ? null : _save)],
    );
  }
}
