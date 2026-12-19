import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../state/google_sign_in_form.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/mock_preset_picker.dart';

/// First-owner setup: shown only while the server has no account yet. The owner signs in with the Google account the
/// server names in `OWNER_EMAIL`; the next steps (name and phone) are the onboarding wizard's.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
