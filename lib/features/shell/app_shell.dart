import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/auth/session.dart';
import '../../core/auth/session_controller.dart';
import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../chats/state/chats_state.dart';
import '../../core/routing/route_guard.dart';
import 'destinations.dart';

/// The frame around every signed-in page: a bottom bar on phones, a side navigation from 1024 px wide.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell, required this.location});

  final StatefulNavigationShell navigationShell;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = destinationFor(location);
    final unread = ref.watch(unreadTotalProvider);
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= Breakpoints.desktop) return _wide(context, ref, current);
        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: AppBottomNav(
            items: [
              for (final d in tabDestinations) AppNavItem(icon: d.icon, label: d.label, count: d.path == Paths.chats && unread > 0 ? unread : null),
              const AppNavItem(icon: AppIcons.more, label: 'עוד'),
            ],
            // The last branch holds every page under "More".
            index: navigationShell.currentIndex,
            onChanged: (i) => i < tabDestinations.length ? context.go(tabDestinations[i].path) : _openMore(context),
          ),
        );
      },
    );
  }

  Widget _wide(BuildContext context, WidgetRef ref, Destination? current) {
    final session = ref.watch(sessionProvider);
    final staff = session is SignedIn ? session.staff : null;
    return Scaffold(
      body: Row(
        children: [
          SideNavigation(
            items: [for (final d in destinations) SideNavItemData(icon: d.icon, label: d.label)],
            index: current == null ? -1 : destinations.indexOf(current),
            onChanged: (i) => context.go(destinations[i].path),
            profileName: staff?.name,
            profileRole: staff == null ? null : _roleLabel(staff.role),
            profileInitials: staff == null ? null : _initials(staff.name),
          ),
          Container(width: 1, color: context.colors.borderDefault),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }

  Future<void> _openMore(BuildContext context) async {
    final picked = await showAppOptionsSheet<Destination>(
      context,
      title: 'עוד',
      selected: destinationFor(location),
      options: [for (final d in moreDestinations) AppOption(d, d.label, icon: d.icon)],
    );
    if (picked != null && context.mounted) context.go(picked.path);
  }

  static String _roleLabel(StaffRole role) => switch (role) {
    StaffRole.owner => 'בעלים',
    StaffRole.admin => 'מנהל',
    StaffRole.staff => 'צוות',
  };

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    return parts.length == 1 ? parts.first.substring(0, 1) : parts.first.substring(0, 1) + parts.last.substring(0, 1);
  }
}
