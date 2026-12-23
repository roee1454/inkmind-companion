import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/route_guard.dart';
import '../../theme/app_theme.dart';
import '../costs/screens/costs_screen.dart';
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
import 'screens/studio_screen.dart';
import 'screens/whatsapp_screen.dart';
import 'settings_paths.dart';
import 'widgets/settings_workspace.dart';

/// `/settings` and the pages under it. The list is a page of the navigation (the bottom bar stays, "More" selected); on a
/// phone every page opened from it has a back arrow and opens over the whole screen, without the bar ([rootKey]). On a
/// computer it opens beside the list ([settingsPage]).
GoRoute settingsRoute(GlobalKey<NavigatorState> rootKey) => GoRoute(
  path: Paths.settings,
  // On a computer the list never stands beside an empty pane: it opens with its first page, the way the customers and the
  // projects open with their first item. A redirect, so the browser's back does not land on the empty list again.
  redirect: (context, state) => state.uri.path == Paths.settings && AppMotion.isWide(context) ? SettingsPaths.whatsapp : null,
  builder: (_, _) => const SettingsScreen(),
  routes: [
    GoRoute(path: 'studio', parentNavigatorKey: rootKey, pageBuilder: (context, state) => settingsPage(context, state, const StudioScreen())),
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
  ],
);

GoRoute closuresRoute() => GoRoute(path: Paths.closures, builder: (_, _) => const ClosuresScreen());
