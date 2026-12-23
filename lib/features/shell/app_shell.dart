import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../onboarding/state/setup_state.dart' show visibleSetupProvider;
import '../onboarding/widgets/setup_strip.dart' show setupBadgeCountProvider;
import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../chats/state/chats_state.dart';
import '../notifications/state/notifications_state.dart';
import '../../core/auth/session_controller.dart' show isAdminProvider;
import '../../core/routing/route_guard.dart';
import '../auth/widgets/biometric_offer_gate.dart';
import '../notifications/permission/notification_permission_gate.dart';
import '../pwa/pwa_install_gate.dart';
import 'destinations.dart';
import 'widgets/more_sheet.dart';
import 'device_apis_sync.dart';

/// The frame around every signed-in page on a phone: the navigation island. From 1024 px wide [DesktopFrame] draws the side
/// navigation instead, around the root navigator.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell, required this.location});

  final StatefulNavigationShell navigationShell;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = destinationFor(location);
    final unread = ref.watch(unreadTotalProvider);
    final unreadNotifications = ref.watch(unreadNotificationsProvider);
    final setupCount = ref.watch(setupBadgeCountProvider);
    // Said once, the moment stage 1 is finished: from here the bot books on its own.
    ref.listen(visibleSetupProvider.select((s) => s?.botReady), (before, now) {
      if (before == false && now == true) {
        AppToast.show(context, 'הבוט מוכן לקבוע תורים. השלב הבא בהגדרות: שהבוט יענה טוב יותר', duration: const Duration(seconds: 6));
      }
    });
    final moreCount = unreadNotifications + (setupCount ?? 0);
    final admin = ref.watch(isAdminProvider);
    final content = DeviceApisSync(child: PwaInstallGate(child: NotificationPermissionGate(child: BiometricOfferGate(child: Builder(
      builder: (context) {
        // On a computer the side navigation is drawn around the whole app by [DesktopFrame]. Decided by the window, as
        // [DesktopFrame] does: the content area is narrower than the window, and measuring it put a tab bar under the side
        // navigation on windows a little over [Breakpoints.desktop].
        if (MediaQuery.sizeOf(context).width >= Breakpoints.desktop) return Scaffold(body: navigationShell);
        return Scaffold(
          // The navigation is an island floating over the page: the page runs under it, and learns the room it takes
          // from its bottom padding.
          extendBody: true,
          body: navigationShell,
          // A page under "More" stands alone: no navigation, a back arrow in its own top bar.
          bottomNavigationBar: current != null && !current.tab ? null : AppBottomNav(
            key: AppBottomNav.frameKey,
            items: [
              for (final d in tabDestinations) AppNavItem(icon: d.icon, label: d.label, count: d.path == Paths.chats && unread > 0 ? unread : null),
              AppNavItem(icon: AppIcons.more, label: 'עוד', count: moreCount > 0 ? moreCount : null),
            ],
            // The last branch holds every page under "More".
            index: navigationShell.currentIndex,
            onChanged: (i) => i < tabDestinations.length ? context.go(tabDestinations[i].path) : _openMore(context, unreadNotifications, setupCount, admin),
          ),
        );
      },
    )))));
    // A page of the navigation other than the one the app opens on has no "back" of its own: the system back (Android back,
    // the browser's when there is no history) takes you to the landing page first and only leaves the app from there.
    // Pages with something under them (a thread, a settings page) pop within their own navigator before this is asked.
    final landing = landingFor(desktop: AppMotion.isWide(context));
    return PopScope(
      canPop: Uri.parse(location).path == landing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(landing);
      },
      child: content,
    );
  }

  Future<void> _openMore(BuildContext context, int unreadNotifications, int? setupCount, bool admin) async {
    final picked = await showMoreSheet(context, selected: destinationFor(location), unreadNotifications: unreadNotifications, setupCount: setupCount, admin: admin);
    if (picked != null && context.mounted) context.go(picked.path);
  }
}
