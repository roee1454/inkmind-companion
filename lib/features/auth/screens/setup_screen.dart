import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_facts.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../state/setup_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/status_icon.dart';

/// First-owner setup: shown only while the server has no account yet.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _studio = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    for (final c in [_studio, _name, _email, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    ref.read(setupFormProvider.notifier).create(
      studioName: _studio.text,
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(setupFormProvider);
    final notifier = ref.read(setupFormProvider.notifier);
    final busy = form.submitting;
    final error = form.error;

    if (error?.code == 'already_bootstrapped') {
      return AuthScaffold(
        title: 'המערכת כבר הוקמה',
        subtitle: 'כבר קיים חשבון מנהל. התחברו כדי להמשיך.',
        status: StatusIconTone.accent,
        statusIcon: AppIcons.info,
        actions: [
          AppButton(
            label: 'מעבר להתחברות',
            expand: true,
            // The guard still believes the server is fresh; ask again and it sends us to login.
            onPressed: () {
              ref.invalidate(needsBootstrapProvider);
              context.go(Paths.login);
            },
          ),
        ],
      );
    }

    return AuthScaffold(
      title: 'הקמת חשבון מנהל',
      subtitle: 'זה החשבון הראשון של הסטודיו. הוא הבעלים של המערכת ויוכל להזמין את שאר הצוות.',
      fields: [
        if (error != null) AppBanner(message: error.message, tone: FeedbackTone.danger),
        AppTextField(
          label: 'שם הסטודיו',
          hint: 'סטודיו דנה',
          controller: _studio,
          enabled: !busy,
          errorText: form.fieldErrors['studioName'],
          textInputAction: TextInputAction.next,
          onChanged: (_) => notifier.clearField('studioName'),
        ),
        AppTextField(
          label: 'שם מלא',
          hint: 'דנה כהן',
          controller: _name,
          enabled: !busy,
          errorText: form.fieldErrors['name'],
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          onChanged: (_) => notifier.clearField('name'),
        ),
        AppTextField(
          label: 'אימייל',
          hint: 'name@studio.com',
          controller: _email,
          enabled: !busy,
          ltr: true,
          keyboardType: TextInputType.emailAddress,
          errorText: form.fieldErrors['email'],
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          onChanged: (_) => notifier.clearField('email'),
        ),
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
          controller: _password,
          enabled: !busy,
          helper: 'לפחות 8 תווים',
          errorText: form.fieldErrors['password'],
          onChanged: (_) => notifier.clearField('password'),
        ),
      ],
      actions: [
        AppButton(label: busy ? 'יוצרים חשבון…' : 'יצירת חשבון', expand: true, loading: busy, onPressed: busy ? null : _submit),
        Text(
          'עמוד ההקמה זמין רק עד שנוצר החשבון הראשון.',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: context.colors.textTertiary),
        ),
      ],
    );
  }
}
