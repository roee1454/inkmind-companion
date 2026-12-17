import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/route_guard.dart';
import '../costs/screens/costs_screen.dart';
import 'logic/bot_journey.dart';
import 'screens/ai_connections_screen.dart';
import 'screens/bot_hours_screen.dart';
import 'screens/bot_messages_screen.dart';
import 'screens/bot_staff_screen.dart';
import 'screens/bot_step_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/closures_screen.dart';
import 'screens/customer_bot_screen.dart';
import 'screens/customer_tracking_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/permissions_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/studio_screen.dart';
import 'screens/whatsapp_screen.dart';
import 'settings_paths.dart';

/// `/settings` and the pages under it. The list is a page of the navigation (the bottom bar stays, "More" selected); every
/// page opened from it has a back arrow and opens over the whole screen, without the bar ([rootKey]).
GoRoute settingsRoute(GlobalKey<NavigatorState> rootKey) => GoRoute(
  path: Paths.settings,
  builder: (_, _) => const SettingsScreen(),
  routes: [
    GoRoute(path: 'studio', parentNavigatorKey: rootKey, builder: (_, _) => const StudioScreen()),
    GoRoute(path: 'whatsapp', parentNavigatorKey: rootKey, builder: (_, _) => const WhatsAppScreen()),
    GoRoute(path: 'calendar', parentNavigatorKey: rootKey, builder: (_, _) => const CalendarSettingsScreen()),
    GoRoute(path: 'tracking', parentNavigatorKey: rootKey, builder: (_, _) => const CustomerTrackingScreen()),
    GoRoute(
      path: 'customer-bot',
      parentNavigatorKey: rootKey,
      builder: (_, _) => const CustomerBotScreen(),
      routes: [
        GoRoute(path: 'hours', parentNavigatorKey: rootKey, builder: (_, _) => const BotHoursScreen()),
        GoRoute(path: 'staff', parentNavigatorKey: rootKey, builder: (_, _) => const BotStaffScreen()),
        GoRoute(path: 'messages', parentNavigatorKey: rootKey, builder: (_, _) => const BotMessagesScreen()),
        GoRoute(path: 'faq', parentNavigatorKey: rootKey, builder: (_, _) => const FaqScreen()),
        GoRoute(
          path: 'step/:n',
          parentNavigatorKey: rootKey,
          redirect: (_, state) =>
              BotStep.ofNumber(int.tryParse(state.pathParameters['n'] ?? '') ?? 0) == null
              ? '${Paths.settings}/customer-bot'
              : null,
          builder: (_, state) => BotStepScreen(step: BotStep.ofNumber(int.parse(state.pathParameters['n']!))!),
        ),
      ],
    ),
    GoRoute(
      path: 'permissions',
      parentNavigatorKey: rootKey,
      builder: (_, _) => const PermissionsScreen(),
    ),
    GoRoute(path: 'notifications', redirect: (_, _) => SettingsPaths.permissions),
    GoRoute(path: 'ai', parentNavigatorKey: rootKey, builder: (_, _) => const AiConnectionsScreen()),
    GoRoute(path: 'costs', parentNavigatorKey: rootKey, builder: (_, _) => const CostsScreen()),
  ],
);

GoRoute closuresRoute() => GoRoute(path: Paths.closures, builder: (_, _) => const ClosuresScreen());
