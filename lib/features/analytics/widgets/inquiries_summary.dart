import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart' show SettingsCard;
import '../data/analytics_models.dart';
import '../logic/analytics_text.dart';

/// The period at a glance: how many new customers wrote, one sentence on what came of them, and how far they got.
class InquiriesSummary extends StatelessWidget {
  const InquiriesSummary({super.key, required this.report});

  final InquiriesReport report;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final r = report;
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('פניות חדשות', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
          Text('${r.inquiries}', style: AppText.displayLarge.copyWith(color: c.textPrimary, fontSize: 40, height: 1.2)),
          // The bars under it say the same, step by step.
          if (!context.onPhone || r.inquiries == 0) const SizedBox(height: Space.xs),
          if (!context.onPhone || r.inquiries == 0) Text(heroSentence(r), style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
          if (r.inquiries > 0) ...[const SizedBox(height: Space.md), StepBars(steps: journeySteps(r))],
        ],
      ),
    );
  }
}
