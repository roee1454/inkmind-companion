import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/passkeys/passkey_service.dart';
import '../../../core/auth/session.dart';
import '../../settings/widgets/biometric_permission_card.dart' show biometricName;
import '../../../core/auth/session_controller.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../state/google_sign_in_form.dart';
import '../state/login_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/mock_preset_picker.dart';
import '../widgets/resend_code_button.dart';

/// Google first, then the device's passkey; the emailed code stays behind a link: the email, then the code.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();

  /// The address a code was sent to, and the wait before another; null while still on the email step.
  String? _sentTo;
  int _wait = 0;

  /// Shows the email form instead of the Google and passkey buttons.
  bool _useCode = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final wait = await ref.read(loginFormProvider.notifier).requestCode(_email.text);
    if (wait != null && mounted) {
      _code.clear();
      setState(() {
        _sentTo = _email.text.trim().toLowerCase();
        _wait = wait;
      });
    }
  }

  Future<int?> _resend() => ref.read(loginFormProvider.notifier).requestCode(_sentTo!);

  Future<void> _verify() async {
    final ok = await ref.read(loginFormProvider.notifier).verify(email: _sentTo!, code: _code.text);
    // The router moves a signed-in user on; a wrong code is cleared so the next try starts empty.
    if (!ok && mounted) _code.clear();
  }

  void _changeEmail() {
    ref.invalidate(loginFormProvider);
    setState(() => _sentTo = null);
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(loginFormProvider);
    final notifier = ref.read(loginFormProvider.notifier);
    final session = ref.watch(sessionProvider);
    final busy = form.submitting;
    final error = form.error;
    final expired = session is SignedOut && session.expired;
    final sentTo = _sentTo;

    if (sentTo != null) {
      final wrongCode = error?.code == 'code_invalid';
      return AuthScaffold(
        title: 'הזינו את הקוד',
        subtitle: 'שלחנו קוד בן 6 ספרות אל $sentTo. הוא תקף ל-10 דקות.',
        fields: [
          if (error != null && !wrongCode) AppBanner(message: error.message, tone: FeedbackTone.danger),
          AppCodeField(
            label: 'קוד אימות',
            controller: _code,
            enabled: !busy,
            autofocus: true,
            errorText: wrongCode ? error!.message : form.fieldErrors['code'],
            onChanged: (_) => notifier.clearField('code'),
            onCompleted: (_) => _verify(),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: Space.sm,
              children: [
                ResendCodeButton(initialSeconds: _wait, enabled: !busy, onResend: _resend),
                AppButton(label: 'החלפת אימייל', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: busy ? null : _changeEmail),
              ],
            ),
          ),
        ],
        actions: [
          AppButton(label: busy ? 'מתחברים…' : 'התחברות', expand: true, loading: busy, onPressed: busy ? null : _verify),
          const MockPresetPicker(),
        ],
      );
    }

    final google = ref.watch(googleSignInFormProvider);
    final googleError = ref.watch(googleReturnErrorProvider);
    final anyBusy = busy || google.submitting;
    final banner = error?.message ?? google.error?.message ?? googleError;

    void showCode(bool value) {
      ref.read(googleReturnErrorProvider.notifier).show(null);
      ref.invalidate(googleSignInFormProvider);
      ref.invalidate(loginFormProvider);
      setState(() => _useCode = value);
    }

    if (!_useCode) {
      return AuthScaffold(
        title: 'התחברות',
        subtitle: 'ברוכים השבים. מתחברים עם חשבון Google של הסטודיו.',
        fields: [
          if (banner != null)
            AppBanner(message: banner, tone: FeedbackTone.danger)
          else if (expired)
            const AppBanner(message: 'ההתחברות פגה. יש להתחבר מחדש.'),
        ],
        actions: [
          GoogleSignInButton(
            loading: google.submitting,
            onPressed: anyBusy
                ? null
                : () {
                    ref.read(googleReturnErrorProvider.notifier).show(null);
                    ref.read(googleSignInFormProvider.notifier).signIn();
                  },
          ),
          if (ref.watch(passkeySupportedProvider).value == true)
            AppButton(
              label: 'כניסה עם ${biometricName()}',
              icon: AppIcons.fingerprint,
              style: AppButtonStyle.secondary,
              expand: true,
              onPressed: anyBusy ? null : notifier.signInWithPasskey,
            ),
          AppButton(label: 'כניסה עם קוד במייל', style: AppButtonStyle.tertiary, expand: true, onPressed: anyBusy ? null : () => showCode(true)),
          const MockPresetPicker(),
        ],
      );
    }

    return AuthScaffold(
      title: 'כניסה עם קוד',
      subtitle: 'נשלח קוד חד-פעמי לאימייל שלכם.',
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
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          onChanged: (_) => notifier.clearField('email'),
          onSubmitted: (_) => busy ? null : _sendCode(),
        ),
      ],
      actions: [
        AppButton(label: busy ? 'שולחים…' : 'שליחת קוד', expand: true, loading: busy, onPressed: busy ? null : _sendCode),
        AppButton(label: 'חזרה לכניסה עם Google', style: AppButtonStyle.tertiary, expand: true, onPressed: busy ? null : () => showCode(false)),
        const MockPresetPicker(),
      ],
    );
  }
}
