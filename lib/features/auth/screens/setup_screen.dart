import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/google/google_sign_in_errors.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../state/google_sign_in_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/mock_preset_picker.dart';

/// First-owner setup: shown only while the server has no account yet. The owner signs in with the Google account the
/// server names in `OWNER_EMAIL`; the next steps (name and phone) are the onboarding wizard's. Another account is
/// refused, and the page then says whose account it wants.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final google = ref.watch(googleSignInFormProvider);
    final error = watchGoogleFailure(ref);
    final problem = error == null ? null : googleAccountProblem(error);
    return AuthScaffold(
      title: problem?.title ?? 'מקימים את הסטודיו',
      subtitle: problem?.body ?? (context.onPhone ? 'נכנסים עם החשבון של בעל הסטודיו.' : 'החשבון הראשון הוא של בעל הסטודיו. אחרי הכניסה מזמינים את הצוות.'),
      fields: [if (error != null && problem == null) AppBanner(message: error.message, tone: FeedbackTone.danger)],
      actions: [
        GoogleSignInButton(
          label: problem == null ? 'המשך עם Google' : 'כניסה עם חשבון אחר',
          loading: google.submitting,
          onPressed: google.submitting
              ? null
              : () {
                  ref.read(googleReturnErrorProvider.notifier).show(null);
                  ref.read(googleSignInFormProvider.notifier).signIn();
                },
        ),
        if (!context.onPhone)
          Text(
            'העמוד הזה נסגר אחרי שנוצר החשבון הראשון.',
            textAlign: TextAlign.center,
            style: context.under.copyWith(color: context.colors.textSecondary),
          ),
        const MockPresetPicker(),
      ],
    );
  }
}
