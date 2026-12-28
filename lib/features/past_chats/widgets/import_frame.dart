import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart';

/// The names of the steps, for the line of steps above each question.
const importSteps = ['קובץ', 'תקופה', 'שיחות'];

/// A step that is one short page: what it says, and under it the bar with what can be done.
class ImportStepPage extends StatelessWidget {
  const ImportStepPage({super.key, required this.children, this.foot});

  final List<Widget> children;
  final Widget? foot;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(top: context.onCard ? Space.sm : Space.lg, bottom: Space.xxl),
          child: _column(context, Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
        ),
      ),
      ?foot,
    ],
  );

  static Widget _column(BuildContext context, Widget child) =>
      context.onCard ? SettingsColumn(child: child) : Padding(padding: const EdgeInsets.symmetric(horizontal: Space.lg), child: child);
}

/// The question of a step, and at most one line of facts under it.
class ImportHeadline extends StatelessWidget {
  const ImportHeadline(this.title, {super.key, this.detail});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.xs,
      children: [
        Text(title, style: AppText.titleLarge.copyWith(color: c.textPrimary)),
        if (detail != null) Text(detail!, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
      ],
    );
  }
}
