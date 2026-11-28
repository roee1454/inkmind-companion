import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/routing/route_guard.dart';
import '../../../ui/ui.dart';
import '../state/login_form.dart';
import '../widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() => ref.read(loginFormProvider.notifier).login(email: _email.text, password: _password.text);

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(loginFormProvider);
    final notifier = ref.read(loginFormProvider.notifier);
    final session = ref.watch(sessionProvider);
    final busy = form.submitting;
    final error = form.error;
    final expired = session is SignedOut && session.expired;

    return AuthScaffold(
      title: 'התחברות',
      subtitle: 'ברוכים השבים. התחברו כדי להמשיך לסטודיו.',
      fields: [
        if (error != null)
          AppBanner(message: error.message, tone: FeedbackTone.danger)
        else if (expired)
          const AppBanner(message: 'ההתחברות פגה. יש להתחבר מחדש.'),
        AppTextField(
          label: 'אימייל',
          hint: 'name@studio.com',
          controller: _email,
          enabled: !busy,
          ltr: true,
          keyboardType: TextInputType.emailAddress,
          errorText: form.fieldErrors['email'],
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          onChanged: (_) => notifier.clearField('email'),
        ),
        AppPasswordField(
          controller: _password,
          enabled: !busy,
          errorText: form.fieldErrors['password'],
          onChanged: (_) => notifier.clearField('password'),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            label: 'שכחתם סיסמה?',
            style: AppButtonStyle.tertiary,
            size: AppButtonSize.small,
            onPressed: busy ? null : () => context.go(Paths.forgotPassword),
          ),
        ),
      ],
      actions: [
        AppButton(label: busy ? 'מתחברים…' : 'התחברות', expand: true, loading: busy, onPressed: busy ? null : _submit),
      ],
    );
  }
}
