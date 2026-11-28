import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../ui/ui.dart';
import '../state/wizard_controller.dart';
import '../state/wizard_state.dart';
import 'calendar_step.dart';
import 'finish_pages.dart';
import 'hours_step.dart';
import 'invite_step.dart';
import 'text_steps.dart';
import 'welcome_page.dart';

/// First-run setup, shown at `/onboarding` until the server says it is complete. The step is state, not a URL.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(wizardProvider);

    if (wizard.loading) return const AppLoader(title: 'מכינים את ההגדרות', subtitle: 'זה ייקח רק רגע');
    final failure = wizard.loadError;
    if (failure != null) {
      return Scaffold(
        body: SafeArea(
          child: AppEmptyState(
            icon: AppIcons.refresh,
            title: 'לא הצלחנו לטעון את ההגדרות',
            description: failure.message,
            actionLabel: 'נסו שוב',
            onAction: ref.read(wizardProvider.notifier).load,
          ),
        ),
      );
    }

    return switch (wizard.step) {
      WizardStep.welcome => const WelcomePage(),
      WizardStep.studioName => const StudioNameStep(),
      WizardStep.phone => const PhoneStep(),
      WizardStep.portfolio => const PortfolioStep(),
      WizardStep.hours => const HoursStep(),
      WizardStep.calendar => const CalendarStep(),
      WizardStep.invite => const InviteStep(),
      WizardStep.allSet => const AllSetPage(),
      WizardStep.incomplete => const IncompletePage(),
    };
  }
}

/// A failure banner for the step's form, or nothing.
Widget? errorBanner(AppError? error) => error == null ? null : AppBanner(message: error.message, tone: FeedbackTone.danger);
