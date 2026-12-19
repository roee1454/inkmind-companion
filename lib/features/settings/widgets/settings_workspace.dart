import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../screens/settings_screen.dart';

/// The settings on a computer: the list stays at the start edge and the page it opened fills the rest, the way the
/// conversations and the projects work. A phone opens each page over the whole screen instead.
class SettingsWorkspace extends StatelessWidget {
  const SettingsWorkspace({super.key, required this.child});
  final Widget child;

  /// Whether [context] is a page shown beside the settings list. Such a page needs no arrow back to the list.
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InWorkspace>() != null;

  @override
  Widget build(BuildContext context) => MasterDetail(
    list: const SettingsScreen(embedded: true),
    emptyIcon: AppIcons.settings,
    emptyText: 'בחרו הגדרה מהרשימה',
    detail: _InWorkspace(child: child),
  );
}

/// `/settings` on a computer with nothing open beside the list. The route opens the first page instead, so this is seen only
/// when a phone-sized window on `/settings` is widened.
class SettingsWorkspaceEmpty extends StatelessWidget {
  const SettingsWorkspaceEmpty({super.key});

  @override
  Widget build(BuildContext context) => const MasterDetail(
    list: SettingsScreen(embedded: true),
    emptyIcon: AppIcons.settings,
    emptyText: 'בחרו הגדרה מהרשימה',
    detail: null,
  );
}

class _InWorkspace extends InheritedWidget {
  const _InWorkspace({required super.child});

  @override
  bool updateShouldNotify(_InWorkspace oldWidget) => false;
}

/// The page of a settings route: beside the list on a computer, over the whole screen on a phone.
Page<void> settingsPage(BuildContext context, GoRouterState state, Widget child) => AppMotion.isWide(context)
    ? NoTransitionPage(key: state.pageKey, child: SettingsWorkspace(child: child))
    : MaterialPage(key: state.pageKey, child: child);

/// Opens a settings page from the list: on a computer it takes the place of the open one, on a phone it goes on top.
void openSettingsPage(BuildContext context, String path) => AppMotion.isWide(context) ? context.go(path) : context.push(path);
