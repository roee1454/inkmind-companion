import 'package:go_router/go_router.dart';

import '../../core/routing/route_guard.dart';
import 'screens/ai_connections_screen.dart';
import 'screens/bot_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/closures_screen.dart';
import 'screens/customer_bot_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/notifications_settings_screen.dart';
import 'screens/payments_screen.dart';
import 'screens/policy_screen.dart';
import 'screens/project_policy_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/studio_screen.dart';
import 'screens/whatsapp_screen.dart';

/// `/settings` and the pages under it. They sit in the same navigation branch as the list, so the bottom bar stays and
/// "More" stays selected while one is open.
GoRoute settingsRoute() => GoRoute(
  path: Paths.settings,
  builder: (_, _) => const SettingsScreen(),
  routes: [
    GoRoute(path: 'studio', builder: (_, _) => const StudioScreen()),
    GoRoute(path: 'whatsapp', builder: (_, _) => const WhatsAppScreen()),
    GoRoute(
      path: 'calendar',
      builder: (_, _) => const CalendarSettingsScreen(),
    ),
    GoRoute(path: 'payments', builder: (_, _) => const PaymentsScreen()),
    GoRoute(path: 'policy', builder: (_, _) => const PolicyScreen()),
    GoRoute(path: 'projects', builder: (_, _) => const ProjectPolicyScreen()),
    GoRoute(path: 'bot', builder: (_, _) => const BotScreen()),
    GoRoute(path: 'customer-bot', builder: (_, _) => const CustomerBotScreen()),
    GoRoute(
      path: 'notifications',
      builder: (_, _) => const NotificationsSettingsScreen(),
    ),
    GoRoute(path: 'ai', builder: (_, _) => const AiConnectionsScreen()),
  ],
);

GoRoute closuresRoute() =>
    GoRoute(path: Paths.closures, builder: (_, _) => const ClosuresScreen());

GoRoute faqRoute() =>
    GoRoute(path: Paths.faq, builder: (_, _) => const FaqScreen());
