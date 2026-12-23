import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../data/health_answer.dart';

/// What the customer answered in the health form, question over answer. An answer that needs a look is marked with a
/// warning tint.
class HealthAnswersList extends StatelessWidget {
  const HealthAnswersList({super.key, required this.answers});

  final List<HealthAnswer> answers;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (answers.isEmpty) {
      return Text('אין תשובות להצגה בהצהרה הזו.', style: AppText.bodySmall.copyWith(color: c.textSecondary));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        Text('מה הלקוח ענה', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
        for (final a in answers)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
            decoration: BoxDecoration(color: a.alert ? c.bgWarningSubtle : c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.xxs,
              children: [
                Text(a.question, style: AppText.caption.copyWith(color: c.textSecondary)),
                Text(a.answer, style: AppText.labelMedium.copyWith(color: a.alert ? c.textWarning : c.textPrimary)),
              ],
            ),
          ),
      ],
    );
  }
}
