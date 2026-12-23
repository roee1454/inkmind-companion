import 'package:material_ui/material_ui.dart';

import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import 'project_panel.dart';

/// A project as a page of its own (`/projects/:id`), the way it opens on a phone. A computer shows the same address as
/// the projects page with this project beside the list (the router picks between them).
class ProjectScreen extends StatelessWidget {
  const ProjectScreen({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.bgCanvas,
    body: SafeArea(child: ProjectPanel(projectId: projectId, onBack: () => goBack(context, fallback: Paths.projects))),
  );
}
