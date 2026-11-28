import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../ui/ui.dart';
import '../data/account_repository.dart';
import '../state/invite_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/invite_card.dart';
import '../widgets/status_icon.dart';

/// Opened from the mailed link: `/invite?token=...`. Checks the link, then asks for a phone and a password.
class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _accept() async {
    final ok = await ref.read(inviteFormProvider.notifier).accept(token: widget.token!, phone: _phone.text, password: _password.text);
    // The link page stays reachable when signed in, so leave it ourselves.
    if (ok && mounted) context.go(Paths.home);
  }

  @override
  Widget build(BuildContext context) {
    final token = widget.token;
    if (token == null || token.isEmpty) return _problem(context, InviteProblem.notFound);

    final check = ref.watch(inviteCheckProvider(token));
    return check.when(
      loading: () => const Scaffold(body: Center(child: AppSpinner(size: SpinnerSize.large))),
      error: (error, _) => Scaffold(
        body: SafeArea(
          child: AppEmptyState(
            icon: AppIcons.refresh,
            title: 'לא הצלחנו לבדוק את ההזמנה',
            description: error is AppError ? error.message : AppError.unexpected.message,
            actionLabel: 'נסו שוב',
            onAction: () => ref.invalidate(inviteCheckProvider(token)),
          ),
        ),
      ),
      data: (invite) => invite.isValid ? _form(context, invite) : _problem(context, invite.problem!),
    );
  }

  Widget _form(BuildContext context, InviteCheck invite) {
    final form = ref.watch(inviteFormProvider);
    final notifier = ref.read(inviteFormProvider.notifier);
    final busy = form.submitting;
    final error = form.error;
    return AuthScaffold(
      title: 'הוזמנתם להצטרף לצוות',
      subtitle: 'כדי להפעיל את החשבון הזינו טלפון ובחרו סיסמה.',
      fields: [
        if (error != null) AppBanner(message: error.message, tone: FeedbackTone.danger),
        InviteCard(name: invite.name!, email: invite.email!, role: invite.role!),
        AppTextField(
          label: 'טלפון',
          hint: '050-1234567',
          controller: _phone,
          enabled: !busy,
          ltr: true,
          keyboardType: TextInputType.phone,
          errorText: form.fieldErrors['phone'],
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumber],
          onChanged: (_) => notifier.clearField('phone'),
        ),
        AppPasswordField(
          label: 'בחירת סיסמה',
          controller: _password,
          enabled: !busy,
          helper: 'לפחות 8 תווים',
          errorText: form.fieldErrors['password'],
          onChanged: (_) => notifier.clearField('password'),
        ),
      ],
      actions: [AppButton(label: busy ? 'מצטרפים…' : 'הצטרפות לצוות', expand: true, loading: busy, onPressed: busy ? null : _accept)],
    );
  }

  Widget _problem(BuildContext context, InviteProblem problem) {
    final (String title, String subtitle, IconData icon, StatusIconTone tone) = switch (problem) {
      InviteProblem.expired => ('פג תוקף ההזמנה', 'פג תוקף ההזמנה. פנו למנהל הסטודיו לקבלת קישור חדש.', AppIcons.clock, StatusIconTone.warning),
      InviteProblem.alreadyAccepted => ('ההזמנה כבר מומשה', 'נא להתחבר עם הסיסמה שנקבעה.', AppIcons.info, StatusIconTone.accent),
      InviteProblem.notFound => ('ההזמנה לא נמצאה', 'ההזמנה לא נמצאה או שאינה תקינה. בדקו שהקישור הועתק במלואו.', AppIcons.alertCircle, StatusIconTone.danger),
    };
    return AuthScaffold(
      title: title,
      subtitle: subtitle,
      status: tone,
      statusIcon: icon,
      actions: [
        AppButton(label: 'מעבר להתחברות', expand: true, onPressed: () => context.go(Paths.login)),
        if (problem == InviteProblem.alreadyAccepted)
          AppButton(label: 'שכחתם סיסמה?', expand: true, style: AppButtonStyle.tertiary, onPressed: () => context.go(Paths.forgotPassword)),
      ],
    );
  }
}
