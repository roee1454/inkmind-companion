import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/account_repository.dart';
import '../state/google_sign_in_form.dart';
import '../state/invite_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/invite_card.dart';
import '../widgets/status_icon.dart';

/// Opened from the mailed link: `/invite?token=...`. Checks the link, then joins with the Google account of the invited
/// address (the server matches it by email); the older phone form stays behind a link.
class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  final _phone = TextEditingController();

  /// Shows the phone form instead of the Google button.
  bool _usePhone = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _accept() async {
    final ok = await ref.read(inviteFormProvider.notifier).accept(token: widget.token!, phone: _phone.text);
    // The link page stays reachable when signed in, so leave it ourselves.
    if (ok && mounted) context.go(landingFor(desktop: AppMotion.isWide(context)));
  }

  Future<void> _google() async {
    ref.read(googleReturnErrorProvider.notifier).show(null);
    final ok = await ref.read(googleSignInFormProvider.notifier).signIn();
    // In the app the session is ready here and the router asks for the profile; on the web the page has left for Google.
    if (ok && mounted) context.go(landingFor(desktop: AppMotion.isWide(context)));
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
    if (!_usePhone) return _googleForm(context, invite);
    final form = ref.watch(inviteFormProvider);
    final notifier = ref.read(inviteFormProvider.notifier);
    final busy = form.submitting;
    final error = form.error;
    return AuthScaffold(
      title: 'הוזמנתם להצטרף לצוות',
      subtitle: 'כדי להפעיל את החשבון הזינו מספר טלפון. בהמשך תתחברו עם קוד שנשלח לאימייל.',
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
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumber],
          onChanged: (_) => notifier.clearField('phone'),
        ),
      ],
      actions: [
        AppButton(label: busy ? 'מצטרפים…' : 'הצטרפות לצוות', expand: true, loading: busy, onPressed: busy ? null : _accept),
        AppButton(
          label: 'חזרה להצטרפות עם Google',
          style: AppButtonStyle.tertiary,
          expand: true,
          onPressed: busy ? null : () => setState(() => _usePhone = false),
        ),
      ],
    );
  }

  Widget _googleForm(BuildContext context, InviteCheck invite) {
    final google = ref.watch(googleSignInFormProvider);
    final error = google.error?.message ?? ref.watch(googleReturnErrorProvider);
    return AuthScaffold(
      title: 'הוזמנתם להצטרף לצוות',
      subtitle: 'מצטרפים עם חשבון Google של ${invite.email}. אחר כך נבקש שם וטלפון.',
      fields: [
        if (error != null) AppBanner(message: error, tone: FeedbackTone.danger),
        InviteCard(name: invite.name!, email: invite.email!, role: invite.role!),
      ],
      actions: [
        GoogleSignInButton(label: 'הצטרפות עם Google', loading: google.submitting, onPressed: google.submitting ? null : _google),
        AppButton(
          label: 'הצטרפות בלי Google',
          style: AppButtonStyle.tertiary,
          expand: true,
          onPressed: google.submitting ? null : () => setState(() => _usePhone = true),
        ),
      ],
    );
  }

  Widget _problem(BuildContext context, InviteProblem problem) {
    final (String title, String subtitle, AppGlyph icon, StatusIconTone tone) = switch (problem) {
      InviteProblem.expired => ('פג תוקף ההזמנה', 'פג תוקף ההזמנה. פנו למנהל הסטודיו לקבלת קישור חדש.', AppIcons.clock, StatusIconTone.warning),
      InviteProblem.alreadyAccepted => ('ההזמנה כבר מומשה', 'אפשר להתחבר עם קוד שיישלח לאימייל.', AppIcons.info, StatusIconTone.accent),
      InviteProblem.notFound => ('ההזמנה לא נמצאה', 'ההזמנה לא נמצאה או שאינה תקינה. בדקו שהקישור הועתק במלואו.', AppIcons.alertCircle, StatusIconTone.danger),
    };
    return AuthScaffold(
      title: title,
      subtitle: subtitle,
      status: tone,
      statusIcon: icon,
      actions: [
        AppButton(label: 'מעבר להתחברות', expand: true, onPressed: () => context.go(Paths.login)),
      ],
    );
  }
}
