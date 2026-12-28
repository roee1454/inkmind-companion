import 'dart:async' show FutureOr;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/route_guard.dart';
import '../../theme/app_theme.dart';
import '../costs/screens/costs_screen.dart';
import '../onboarding/state/setup_state.dart';
import '../past_chats/screens/import_screen.dart';
import 'logic/bot_journey.dart';
import 'screens/ai_connections_screen.dart';
import 'screens/bot_context_screen.dart';
import 'screens/bot_hours_screen.dart';
import 'screens/bot_messages_screen.dart';
import 'screens/bot_staff_screen.dart';
import 'screens/bot_template_screen.dart';
import 'screens/bot_step_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/closures_screen.dart';
import 'screens/customer_bot_screen.dart';
import 'screens/customer_tracking_screen.dart';
import 'screens/display_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/notification_choices_screen.dart';
import 'screens/permissions_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/whatsapp_screen.dart';
import 'settings_paths.dart';
import 'state/settings_state.dart';
import 'widgets/settings_workspace.dart';

/// What `/settings` opens on a computer: the setup while the bot cannot book yet, otherwise the first page of the list. By
/// address the setup has not come yet; it is waited for, but not for long.
FutureOr<String?> _firstPage(BuildContext context) {
  final container = ProviderScope.containerOf(context, listen: false);
  if (!container.read(settingsViewerProvider).isAdmin) return SettingsPaths.whatsapp;
  String page() => container.read(setupBlocksBotProvider) ? SettingsPaths.setup : SettingsPaths.whatsapp;
  final setup = container.read(setupProvider);
  if (setup.hasValue || setup.hasError) return page();
  return container.read(setupProvider.future).then((_) => page()).timeout(const Duration(seconds: 2), onTimeout: page).catchError((_) => SettingsPaths.whatsapp);
}

/// `/settings` and the pages under it. The list is a page of the navigation (the bottom bar stays, "More" selected); on a
/// phone every page opened from it has a back arrow and opens over the whole screen, without the bar ([rootKey]). On a
/// computer it opens beside the list ([settingsPage]).
GoRoute settingsRoute(GlobalKey<NavigatorState> rootKey) => GoRoute(
  path: Paths.settings,
  // On a computer the list never stands beside an empty pane: it opens with its first page, the way the customers and the
  // projects open with their first item. A redirect, so the browser's back does not land on the empty list again.
  redirect: (context, state) => state.uri.path == Paths.settings && AppMotion.isWide(context) ? _firstPage(context) : null,
  builder: (_, _) => const SettingsScreen(),
  routes: [
    GoRoute(
      path: 'setup',
      parentNavigatorKey: rootKey,
      redirect: (context, _) => AppMotion.isWide(context) ? null : Paths.settings,
      pageBuilder: (context, state) => settingsPage(context, state, const SetupScreen()),
    ),
    GoRoute(path: 'whatsapp', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const WhatsAppScreen())),
    GoRoute(path: 'calendar', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const CalendarSettingsScreen())),
    GoRoute(path: 'tracking', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const CustomerTrackingScreen())),
    GoRoute(
      path: 'customer-bot',
      parentNavigatorKey: rootKey,
      pageBuilder: (context, state) => settingsPage(context, state, const CustomerBotScreen()),
      routes: [
        GoRoute(path: 'hours', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const BotHoursScreen())),
        GoRoute(path: 'staff', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const BotStaffScreen())),
        GoRoute(path: 'messages', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const BotMessagesScreen())),
        GoRoute(path: 'faq', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const FaqScreen())),
        GoRoute(path: 'context', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const BotContextScreen())),
        GoRoute(
          path: 'templates/:key',
          parentNavigatorKey: rootKey,
          pageBuilder: (context, state) => settingsPage(context, state, BotTemplateScreen(templateKey: state.pathParameters['key']!)),
        ),
        GoRoute(
          path: 'step/:n',
          parentNavigatorKey: rootKey,
          redirect: (_, state) =>
              BotStep.ofNumber(int.tryParse(state.pathParameters['n'] ?? '') ?? 0) == null
              ? '${Paths.settings}/customer-bot'
              : null,
          pageBuilder: (context, state) => settingsPage(context, state, BotStepScreen(step: BotStep.ofNumber(int.parse(state.pathParameters['n']!))!)),
        ),
      ],
    ),
    GoRoute(
      path: 'permissions',
      parentNavigatorKey: rootKey,
      pageBuilder: (context, state) => settingsPage(context, state, const PermissionsScreen()),
      routes: [
        GoRoute(path: 'notifications', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const NotificationChoicesScreen())),
      ],
    ),
    GoRoute(path: 'display', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const DisplayScreen())),
    GoRoute(path: 'notifications', redirect: (_, _) => SettingsPaths.permissions),
    GoRoute(path: 'ai', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const AiConnectionsScreen())),
    GoRoute(path: 'costs', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const CostsScreen())),
    GoRoute(path: 'past-chats', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const ImportScreen())),
  ],
);

GoRoute closuresRoute() => GoRoute(path: Paths.closures, builder: (_, _) => const ClosuresScreen());
