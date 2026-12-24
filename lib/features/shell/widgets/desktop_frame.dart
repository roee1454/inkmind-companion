import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../onboarding/widgets/setup_strip.dart' show setupBadgeCountProvider;
import '../../../app/app_router.dart';
import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart' show initialsOf;
import '../../chats/state/chats_state.dart';
import '../../notifications/state/notifications_state.dart';
import '../../team/state/team_state.dart';
import '../destinations.dart';
import 'command_palette.dart';
import 'modal_scrim.dart';

/// The computer's frame around every signed-in page: the side navigation, a white column or an
/// island beside the page, stays put and pages open beside it.
///
/// It wraps the root navigator, so a page that covers the whole phone screen (a conversation, a settings page) opens in
/// the content area here, and the navigation never disappears. Under [Breakpoints.desktop], on the sign-in pages and
/// on setup it adds nothing.
class DesktopFrame extends ConsumerStatefulWidget {
  const DesktopFrame({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DesktopFrame> createState() => _DesktopFrameState();
}

class _DesktopFrameState extends ConsumerState<DesktopFrame> {
  GoRouter? _router;

  void _follow(GoRouter router) {
    if (identical(router, _router)) return;
    _router?.routerDelegate.removeListener(_changed);
    _router = router..routerDelegate.addListener(_changed);
  }

  /// The router reports a new address while it builds its first page too; redraw after that build, not during it.
  void _changed() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_changed);
    super.dispose();
  }

  bool _paletteOpen = false;

  Future<void> _palette(GoRouter router) async {
    final nav = router.routerDelegate.navigatorKey.currentContext;
    if (nav == null || _paletteOpen) return;
    _paletteOpen = true;
    await showCommandPalette(nav, onOpen: router.go);
    _paletteOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    _follow(router);
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;
    final current = destinationFor(router.routerDelegate.currentConfiguration.uri.path);
    if (!wide || current == null) return widget.child;
    // Ctrl+K (⌘K on a Mac) finds anything from any page.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () => _palette(router),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () => _palette(router),
      },
      child: _Frame(current: current, onGo: router.go, child: widget.child),
    );
  }
}

class _Frame extends ConsumerWidget {
  const _Frame({required this.current, required this.onGo, required this.child});

  final Destination current;
  final void Function(String path) onGo;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final session = ref.watch(sessionProvider);
    final staff = session is SignedIn ? session.staff : null;
    final avatarUrl = ref.watch(myAvatarUrlProvider).value;
    final unreadChats = ref.watch(unreadTotalProvider);
    final unreadNotifications = ref.watch(unreadNotificationsProvider);
    final setupCount = ref.watch(setupBadgeCountProvider);
    int? countFor(Destination d) => switch (d.path) {
      Paths.chats when unreadChats > 0 => unreadChats,
      Paths.settings => setupCount,
      Paths.notifications when unreadNotifications > 0 => unreadNotifications,
      _ => null,
    };
    // A page opened by address stays listed, so the navigation always marks where you are.
    final items = [for (final d in destinations) if (!d.adminOnly || (staff?.isAdmin ?? false) || d == current) d];
    // The overlay is for what covers the whole window, the navigation too; pages and dialogs have the navigator's own.
    return Overlay.wrap(
      child: PageArrival(
        page: current.path,
        child: Material(
          color: c.bgCanvas,
          child: Stack(
            children: [
              Row(
                children: [
                  SideNavigation(
                    key: SideNavigation.frameKey,
                    items: [for (final d in items) SideNavItemData(icon: d.icon, label: d.label, count: countFor(d))],
                    index: items.indexOf(current),
                    onChanged: (i) => onGo(items[i].path),
                    profileName: staff?.name,
                    profileRole: staff == null ? null : roleLabel(staff.role),
                    profileInitials: staff == null ? null : initialsOf(staff.name),
                    profileImage: avatarUrl == null ? null : NetworkImage(avatarUrl),
                  ),
                  Expanded(
                    child: DeskScope(
                      desk: Desk.page,
                      child: TooltipTheme(
                        data: TooltipThemeData(
                          padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 7),
                          decoration: BoxDecoration(color: c.actionPrimary, borderRadius: Radii.circular(10)),
                          textStyle: AppText.bodySmall.copyWith(color: c.textOnPrimary),
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ],
              ),
              // A dialog dims the whole window: its own barrier covers the page, this covers the navigation beside it.
              PositionedDirectional(start: 0, top: 0, bottom: 0, width: SideNavigation.widthOf(context), child: const ModalScrimLayer()),
            ],
          ),
        ),
      ),
    );
  }
}

String roleLabel(StaffRole role) => switch (role) {
  StaffRole.owner => 'בעלים',
  StaffRole.admin => 'מנהל',
  StaffRole.staff => 'צוות',
};
