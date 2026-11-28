import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../ui/ui.dart';
import '../state/reset_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/status_icon.dart';

enum _ResetStep { form, done, linkProblem }

/// Opened from the mailed link: `/reset-password?token=...`.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _password = TextEditingController();
  late _ResetStep _step = (widget.token == null || widget.token!.isEmpty) ? _ResetStep.linkProblem : _ResetStep.form;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final notifier = ref.read(resetFormProvider.notifier);
    final ok = await notifier.save(token: widget.token!, password: _password.text);
    if (!mounted) return;
    if (ok) {
      setState(() => _step = _ResetStep.done);
    } else if (ref.read(resetFormProvider).error?.code == 'reset_token_invalid') {
      setState(() => _step = _ResetStep.linkProblem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(resetFormProvider);
    final busy = form.submitting;
    final error = form.error;

    switch (_step) {
      case _ResetStep.done:
        return AuthScaffold(
          title: 'הסיסמה עודכנה',
          subtitle: 'כל ההתחברויות הקודמות הסתיימו. התחברו עם הסיסמה החדשה.',
          status: StatusIconTone.success,
          statusIcon: AppIcons.check,
          actions: [AppButton(label: 'מעבר להתחברות', expand: true, onPressed: () => context.go(Paths.login))],
        );
      case _ResetStep.linkProblem:
        return AuthScaffold(
          title: 'הקישור פג תוקף',
          subtitle: 'הקישור פג תוקף או שאינו תקין. יש לבקש איפוס סיסמה חדש.',
          status: StatusIconTone.warning,
          statusIcon: AppIcons.clock,
          actions: [
            AppButton(label: 'בקשת קישור חדש', expand: true, onPressed: () => context.go(Paths.forgotPassword)),
            AppButton(label: 'חזרה להתחברות', expand: true, style: AppButtonStyle.tertiary, onPressed: () => context.go(Paths.login)),
          ],
        );
      case _ResetStep.form:
        return AuthScaffold(
          title: 'בחירת סיסמה חדשה',
          subtitle: 'בחרו סיסמה חדשה לחשבון. כל ההתחברויות הקיימות יסתיימו.',
          fields: [
            if (error != null) AppBanner(message: error.message, tone: FeedbackTone.danger),
            AppPasswordField(
              label: 'סיסמה חדשה',
              controller: _password,
              enabled: !busy,
              helper: 'לפחות 8 תווים',
              errorText: form.fieldErrors['password'],
              onChanged: (_) => ref.read(resetFormProvider.notifier).clearField('password'),
            ),
          ],
          actions: [AppButton(label: busy ? 'שומרים…' : 'שמירת סיסמה', expand: true, loading: busy, onPressed: busy ? null : _save)],
        );
    }
  }
}
