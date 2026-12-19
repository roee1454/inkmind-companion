import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_facts.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../state/google_sign_in_form.dart';
import '../state/setup_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/mock_preset_picker.dart';
import '../widgets/resend_code_button.dart';
import '../widgets/status_icon.dart';

/// First-owner setup: shown only while the server has no account yet. The owner signs in with the Google account the
/// server names in `OWNER_EMAIL`; the emailed-code form stays behind a link.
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
  final _code = TextEditingController();

  /// The wait before another code can be asked for, set once the first one was sent; null on the details step.
  int? _wait;

  /// Shows the details-and-code form instead of the Google button.
  bool _useCode = false;

  @override
  void dispose() {
    for (final c in [_studio, _name, _email, _phone, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _sendCode() async {
    final wait = await ref.read(setupFormProvider.notifier).sendCode(
      studioName: _studio.text,
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
    );
    if (wait != null && mounted) {
      _code.clear();
      setState(() => _wait = wait);
    }
  }

  Future<int?> _resend() => ref.read(setupFormProvider.notifier).resendCode(_email.text);

  Future<void> _create() async {
    final ok = await ref.read(setupFormProvider.notifier).create(
      studioName: _studio.text,
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
      code: _code.text,
    );
    if (!ok && mounted) _code.clear();
  }

  void _backToDetails() {
    ref.invalidate(setupFormProvider);
    setState(() => _wait = null);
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

    if (!_useCode) return _google(context);

    final wait = _wait;
    if (wait != null) {
      final wrongCode = error?.code == 'code_invalid';
      return AuthScaffold(
        title: 'הזינו את הקוד',
        subtitle: 'שלחנו קוד בן 6 ספרות אל ${_email.text.trim().toLowerCase()}. הקוד מוכיח שהכתובת שלכם.',
        fields: [
          if (error != null && !wrongCode) AppBanner(message: error.message, tone: FeedbackTone.danger),
          AppCodeField(
            label: 'קוד אימות',
            controller: _code,
            enabled: !busy,
            autofocus: true,
            errorText: wrongCode ? error!.message : form.fieldErrors['code'],
            onChanged: (_) => notifier.clearField('code'),
            onCompleted: (_) => _create(),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: Space.sm,
              children: [
                ResendCodeButton(initialSeconds: wait, enabled: !busy, onResend: _resend),
                AppButton(label: 'חזרה לפרטים', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: busy ? null : _backToDetails),
              ],
            ),
          ),
        ],
        actions: [
          AppButton(label: busy ? 'יוצרים חשבון…' : 'יצירת חשבון', expand: true, loading: busy, onPressed: busy ? null : _create),
        ],
      );
    }

    return AuthScaffold(
      title: 'הקמת חשבון מנהל',
      subtitle: 'זה החשבון הראשון של הסטודיו. הוא הבעלים של המערכת ויוכל להזמין את שאר הצוות. נשלח קוד לאימייל כדי לאמת אותו.',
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
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumber],
          onChanged: (_) => notifier.clearField('phone'),
        ),
      ],
      actions: [
        AppButton(label: busy ? 'שולחים…' : 'שליחת קוד לאימייל', expand: true, loading: busy, onPressed: busy ? null : _sendCode),
        AppButton(
          label: 'חזרה להקמה עם Google',
          style: AppButtonStyle.tertiary,
          expand: true,
          onPressed: busy
              ? null
              : () {
                  ref.invalidate(setupFormProvider);
                  setState(() => _useCode = false);
                },
        ),
        Text(
          'עמוד ההקמה זמין רק עד שנוצר החשבון הראשון.',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: context.colors.textTertiary),
        ),
        const MockPresetPicker(),
      ],
    );
  }

  Widget _google(BuildContext context) {
    final google = ref.watch(googleSignInFormProvider);
    final error = google.error?.message ?? ref.watch(googleReturnErrorProvider);
    return AuthScaffold(
      title: 'הקמת חשבון מנהל',
      subtitle: 'זה החשבון הראשון של הסטודיו. מתחברים עם חשבון Google שהוגדר בשרת כבעלים, והוא יוכל להזמין את שאר הצוות.',
      fields: [if (error != null) AppBanner(message: error, tone: FeedbackTone.danger)],
      actions: [
        GoogleSignInButton(
          loading: google.submitting,
          onPressed: google.submitting
              ? null
              : () {
                  ref.read(googleReturnErrorProvider.notifier).show(null);
                  ref.read(googleSignInFormProvider.notifier).signIn();
                },
        ),
        AppButton(
          label: 'הקמה עם קוד במייל',
          style: AppButtonStyle.tertiary,
          expand: true,
          onPressed: google.submitting
              ? null
              : () {
                  ref.read(googleReturnErrorProvider.notifier).show(null);
                  setState(() => _useCode = true);
                },
        ),
        Text(
          'עמוד ההקמה זמין רק עד שנוצר החשבון הראשון.',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: context.colors.textTertiary),
        ),
        const MockPresetPicker(),
      ],
    );
  }
}
