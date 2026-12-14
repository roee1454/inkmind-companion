import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth/session.dart';
import '../core/auth/session_controller.dart';
import '../core/errors/app_error.dart';
import '../ui/ui.dart';
import '../core/routing/app_facts.dart';

/// Shown while the app finds out who is signed in and what the server needs. Offers a retry when it cannot.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final bootstrap = ref.watch(needsBootstrapProvider);
    final onboarding = ref.watch(onboardingCompletedProvider);

    final failure = session is SessionUnavailable
        ? session.error
        : (bootstrap.hasError
              ? bootstrap.error
              : (onboarding.hasError ? onboarding.error : null));
    if (failure == null) return const AppLoader();

    return Scaffold(
      body: SafeArea(
        child: AppEmptyState(
          icon: AppIcons.refresh,
          title: 'לא הצלחנו להתחבר',
          description: failure is AppError
              ? failure.message
              : AppError.unexpected.message,
          actionLabel: 'נסו שוב',
          onAction: () {
            ref.invalidate(needsBootstrapProvider);
            ref.invalidate(onboardingCompletedProvider);
            if (session is SessionUnavailable)
              ref.read(sessionProvider.notifier).retryRestore();
          },
        ),
      ),
    );
  }
}
