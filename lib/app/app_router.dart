import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth/session_controller.dart';
import '../core/routing/route_guard.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/invite_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';
import '../features/auth/screens/setup_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/shell/destinations.dart';
import '../features/shell/widgets/destination_page.dart';
import '../playground/playground_screen.dart';
import '../ui/ui.dart';
import '../core/routing/app_facts.dart';
import 'splash_screen.dart';
import 'theme_mode.dart';

/// Routes the app answers to. The same paths are the web URLs and the links in mails.
final routerProvider = Provider<GoRouter>((ref) {
  final changes = ValueNotifier<int>(0);
  void changed(Object? _, Object? _) => changes.value++;
  ref.listen(sessionProvider, changed);
  ref.listen(needsBootstrapProvider, changed);
  ref.listen(onboardingCompletedProvider, changed);

  final router = GoRouter(
    initialLocation: Paths.splash,
    refreshListenable: changes,
    redirect: (context, state) {
      final guard = redirectFor(
        session: ref.read(sessionProvider),
        needsBootstrap: ref.read(needsBootstrapProvider).value,
        onboardingCompleted: ref.read(onboardingCompletedProvider).value,
        location: state.uri,
      );
      if (guard != null) return guard;
      // An address the app does not know opens home, so an old or mistyped link is never a dead end.
      return _isKnown(state.uri.path) ? null : Paths.home;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: Paths.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Paths.setup, builder: (_, _) => const SetupScreen()),
      GoRoute(path: Paths.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Paths.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: Paths.resetPassword, builder: (_, state) => ResetPasswordScreen(token: state.uri.queryParameters['token'])),
      GoRoute(path: Paths.invite, builder: (_, state) => InviteScreen(token: state.uri.queryParameters['token'])),
      GoRoute(path: Paths.onboarding, builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell, location: state.uri.toString()),
        branches: [
          for (final d in tabDestinations) StatefulShellBranch(routes: [_page(d)]),
          // One branch for everything under "More", so the last tab stays selected inside it.
          StatefulShellBranch(routes: [for (final d in moreDestinations) _page(d)]),
        ],
      ),
      if (kDebugMode) GoRoute(path: Paths.playground, builder: (_, _) => _Playground()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    changes.dispose();
  });
  return router;
});

class _Playground extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => PlaygroundScreen(themeMode: ref.watch(themeModeProvider));
}

GoRoute _page(Destination d) => GoRoute(
  path: d.path,
  builder: (_, _) => DestinationPage(
    destination: d,
    // Sign-out lives on the settings page until it has real content.
    children: d.path == Paths.settings
        ? [Consumer(builder: (context, ref, _) => AppButton(label: 'התנתקות', style: AppButtonStyle.secondary, onPressed: ref.read(sessionProvider.notifier).logout))]
        : const [],
  ),
);

const _utilityPaths = {
  '/',
  Paths.splash,
  Paths.setup,
  Paths.login,
  Paths.forgotPassword,
  Paths.resetPassword,
  Paths.invite,
  Paths.onboarding,
  Paths.playground,
};

bool _isKnown(String path) => _utilityPaths.contains(path) || destinationFor(path) != null;
