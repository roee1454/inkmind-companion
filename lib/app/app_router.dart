import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth/session_controller.dart';
import '../core/routing/app_links.dart';
import '../core/routing/route_guard.dart';
import '../features/auth/screens/google_return_screen.dart';
import '../features/auth/screens/invite_screen.dart';
import '../features/calendar/screens/calendar_screen.dart';
import '../features/calendar/widgets/calendar_link.dart';
import '../features/chats/screens/inbox_screen.dart';
import '../features/chats/screens/thread_screen.dart';
import '../features/customers/screens/customer_screen.dart';
import '../features/customers/screens/customers_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/past_chats/screens/history_screen.dart';
import '../features/past_chats/screens/past_chat_screen.dart';
import '../features/payments/screens/payments_screen.dart';
import '../features/projects/screens/project_screen.dart';
import '../features/projects/screens/projects_screen.dart';
import '../features/auth/screens/biometric_offer_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/state/biometric_offer.dart';
import '../features/bot_cards/screens/decisions_screen.dart';
import '../features/waitlist/screens/waitlist_screen.dart';
import '../features/analytics/screens/analytics_screen.dart';
import '../features/auth/screens/setup_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/shell/widgets/fading_branches.dart';
import '../features/shell/widgets/modal_scrim.dart';
import '../features/shell/destinations.dart';
import '../features/settings/settings_routes.dart';
import '../features/home/screens/home_screen.dart';
import '../features/shell/widgets/destination_page.dart';
import '../features/team/screens/team_screen.dart';
import '../playground/playground_screen.dart';
import '../core/routing/app_facts.dart';
import '../theme/app_theme.dart';
import 'splash_screen.dart';
import 'theme_mode.dart';

/// Routes the app answers to. The same paths are the web URLs and the links in mails.
final routerProvider = Provider<GoRouter>((ref) {
  final changes = ValueNotifier<int>(0);
  void changed(Object? _, Object? _) => changes.value++;
  ref.listen(sessionProvider, changed);
  ref.listen(needsBootstrapProvider, changed);
  ref.listen(onboardingCompletedProvider, changed);
  ref.listen(biometricOfferPendingProvider, changed);

  // The thread opens over the tab bar (full screen), so it lives on the root navigator.
  final rootKey = GlobalKey<NavigatorState>();

  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: Paths.splash,
    // Every navigator tells the computer's frame about its dialogs, so the side navigation dims with them.
    observers: [ModalScrim.instance.observer()],
    refreshListenable: changes,
    redirect: (context, state) {
      final guard = redirectFor(
        session: ref.read(sessionProvider),
        needsBootstrap: ref.read(needsBootstrapProvider).value,
        onboardingCompleted: ref.read(onboardingCompletedProvider).value,
        biometricOffer: ref.read(biometricOfferPendingProvider),
        location: state.uri,
        desktop: (MediaQuery.maybeSizeOf(context)?.width ?? 0) >= Breakpoints.desktop,
      );
      if (guard != null) return guard;
      if (state.uri.path == Paths.botCards) return Paths.decisions;
      // An address the app does not know opens home, so an old or mistyped link is never a dead end.
      return _isKnown(state.uri.path) ? null : Paths.landing;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: Paths.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Paths.setup, builder: (_, _) => const SetupScreen()),
      GoRoute(path: Paths.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: Paths.invite,
        builder: (_, state) =>
            InviteScreen(token: state.uri.queryParameters['token']),
      ),
      GoRoute(path: Paths.googleReturn, builder: (_, state) => GoogleReturnScreen(query: state.uri.queryParameters)),
      GoRoute(path: Paths.biometric, builder: (_, _) => const BiometricOfferScreen()),
      GoRoute(
        path: Paths.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      StatefulShellRoute(
        navigatorContainerBuilder: (context, shell, children) => FadingBranches(
          currentIndex: shell.currentIndex,
          children: children,
        ),
        builder: (context, state, shell) =>
            AppShell(navigationShell: shell, location: state.uri.toString()),
        branches: [
          for (final d in tabDestinations)
            StatefulShellBranch(observers: [ModalScrim.instance.observer()], routes: [_page(d, rootKey)]),
          // One branch for everything under "More", so the last tab stays selected inside it.
          StatefulShellBranch(
            observers: [ModalScrim.instance.observer()],
            routes: [for (final d in otherDestinations) _page(d, rootKey)],
          ),
        ],
      ),
      if (kDebugMode)
        GoRoute(path: Paths.playground, builder: (_, _) => _Playground()),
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
  Widget build(BuildContext context, WidgetRef ref) =>
      PlaygroundScreen(themeMode: ref.watch(themeModeProvider));
}

GoRoute _pageRoute(Destination d, GlobalKey<NavigatorState> rootKey) => GoRoute(
  path: d.path,
  routes: d.path == Paths.chats
      ? [
          // Before ':id', so "decisions" is never read as a conversation id.
          GoRoute(
            path: 'decisions',
            parentNavigatorKey: rootKey,
            builder: (_, _) => const DecisionsScreen(),
          ),
          for (final path in const ['history', 'history/:past'])
            GoRoute(
              path: path,
              parentNavigatorKey: rootKey,
              // As with a conversation: on a computer the chat stands beside the list of the archive.
              pageBuilder: (context, state) {
                final id = state.pathParameters['past'];
                return AppMotion.isWide(context)
                    ? NoTransitionPage(key: const ValueKey('history-workspace'), child: HistoryScreen(selectedId: id))
                    : MaterialPage(key: state.pageKey, child: id == null ? const HistoryScreen() : PastChatScreen(id: id));
              },
            ),
          GoRoute(
            path: ':id',
            parentNavigatorKey: rootKey,
            // A phone opens the conversation as its own page. A computer shows it in the conversations workspace,
            // beside the list: one page for every conversation (same key), so picking another swaps it in place.
            pageBuilder: (context, state) {
              final id = state.pathParameters['id']!;
              return AppMotion.isWide(context)
                  ? NoTransitionPage(key: const ValueKey('chats-workspace'), child: InboxScreen(selectedId: id))
                  : MaterialPage(key: state.pageKey, child: ThreadScreen(chatId: id));
            },
          ),
        ]
      : d.path == Paths.customers
      ? [
          GoRoute(
            path: ':id',
            parentNavigatorKey: rootKey,
            // As with a conversation: a page of its own on a phone, and on a computer the customers page with this
            // card open beside the list, so the address names the customer and the browser's back returns to it.
            pageBuilder: (context, state) {
              final id = state.pathParameters['id']!;
              return AppMotion.isWide(context)
                  ? NoTransitionPage(key: const ValueKey('customers-workspace'), child: CustomersScreen(selectedId: id))
                  : MaterialPage(key: state.pageKey, child: CustomerScreen(customerId: id));
            },
          ),
        ]
      : d.path == Paths.projects
      ? [
          GoRoute(
            path: ':id',
            parentNavigatorKey: rootKey,
            pageBuilder: (context, state) {
              final id = state.pathParameters['id']!;
              return AppMotion.isWide(context)
                  ? NoTransitionPage(key: const ValueKey('projects-workspace'), child: ProjectsScreen(selectedId: id))
                  : MaterialPage(key: state.pageKey, child: ProjectScreen(projectId: id));
            },
          ),
        ]
      : const [],
  builder: d.path == Paths.chats
      ? (_, _) => const InboxScreen()
      : d.path == Paths.customers
      ? (_, _) => const CustomersScreen()
      : d.path == Paths.calendar
      // A link to a day (`/calendar?day=2026-12-29&staff=<id>`) opens the calendar on it.
      ? (_, state) => CalendarLink(
          day: AppLinks.dayOf(state.uri.queryParameters[AppLinks.dayParam]),
          staffId: state.uri.queryParameters[AppLinks.staffParam],
          child: const CalendarScreen(),
        )
      : d.path == Paths.projects
      ? (_, _) => const ProjectsScreen()
      : d.path == Paths.notifications
      ? (_, _) => const NotificationsScreen()
      : d.path == Paths.payments
      ? (_, _) => const PaymentsScreen()
      : d.path == Paths.team
      // A link to a member (`/team?member=<id>`) opens the team with that member shown.
      ? (_, state) => TeamScreen(memberId: state.uri.queryParameters[AppLinks.memberParam])
      : d.path == Paths.waitlist
      ? (_, _) => const WaitlistScreen()
      : d.path == Paths.home
      ? (_, _) => const HomeScreen()
      : d.path == Paths.analytics
      ? (_, _) => const AnalyticsScreen()
      : (_, _) => DestinationPage(destination: d),
);

/// The real screens that live outside the list's own builder (settings and the pages opened from it), else the destination's route.
GoRoute _page(Destination d, GlobalKey<NavigatorState> rootKey) =>
    switch (d.path) {
      Paths.settings => settingsRoute(rootKey),
      Paths.closures => closuresRoute(),
      _ => _pageRoute(d, rootKey),
    };

const _utilityPaths = {
  '/',
  Paths.splash,
  Paths.setup,
  Paths.login,
  Paths.invite,
  Paths.googleReturn,
  Paths.onboarding,
  Paths.biometric,
  Paths.playground,
};

bool _isKnown(String path) =>
    _utilityPaths.contains(path) || destinationFor(path) != null;
