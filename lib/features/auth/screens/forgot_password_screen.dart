import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../ui/ui.dart';
import '../state/forgot_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/status_icon.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final ok = await ref.read(forgotFormProvider.notifier).request(_email.text);
    if (ok && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(forgotFormProvider);
    final busy = form.submitting;
    final error = form.error;
    void toLogin() => context.go(Paths.login);

    if (_sent) {
      return AuthScaffold(
        title: 'בדקו את תיבת הדואר',
        subtitle: 'אם קיים חשבון עם האימייל שהוזן, נשלח אליו קישור לאיפוס הסיסמה.',
        status: StatusIconTone.accent,
        statusIcon: AppIcons.mail,
        actions: [
          AppButton(label: 'חזרה להתחברות', expand: true, onPressed: toLogin),
          AppButton(
            label: 'לא הגיע מייל? שליחה חוזרת',
            expand: true,
            style: AppButtonStyle.tertiary,
            loading: busy,
            onPressed: busy ? null : _send,
          ),
        ],
      );
    }

    return AuthScaffold(
      title: 'שכחתם סיסמה?',
      subtitle: 'הזינו את האימייל של החשבון ונשלח אליו קישור לאיפוס הסיסמה.',
      fields: [
        if (error != null) AppBanner(message: error.message, tone: FeedbackTone.danger),
        AppTextField(
          label: 'אימייל',
          hint: 'name@studio.com',
          controller: _email,
          enabled: !busy,
          ltr: true,
          keyboardType: TextInputType.emailAddress,
          errorText: form.fieldErrors['email'],
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onChanged: (_) => ref.read(forgotFormProvider.notifier).clearField('email'),
          onSubmitted: (_) => _send(),
        ),
      ],
      actions: [
        AppButton(label: 'שליחת קישור', expand: true, loading: busy, onPressed: busy ? null : _send),
        AppButton(label: 'חזרה להתחברות', expand: true, style: AppButtonStyle.tertiary, onPressed: busy ? null : toLogin),
      ],
    );
  }
}
