import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../state/projects_state.dart';
import 'project_panel.dart';

/// A project as a page of its own (`/projects/:id`), the way it opens on a phone.
/// On a wide screen the project belongs beside the list, so the link opens the list with this project selected.
class ProjectScreen extends ConsumerStatefulWidget {
  const ProjectScreen({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<ProjectScreen> createState() => _ProjectScreenState();
}

class _ProjectScreenState extends ConsumerState<ProjectScreen> {
  bool _redirected = false;

  void _back() => goBack(context, fallback: Paths.projects);

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= Breakpoints.desktop) {
      if (!_redirected) {
        _redirected = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ref.read(selectedProjectProvider.notifier).set(widget.projectId);
          context.go(Paths.projects);
        });
      }
      return const SizedBox.shrink();
    }
    return Scaffold(
      backgroundColor: context.colors.bgCanvas,
      body: SafeArea(child: ProjectPanel(projectId: widget.projectId, onBack: _back)),
    );
  }
}
