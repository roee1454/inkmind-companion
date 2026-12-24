import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/app_phone.dart';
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
      return Text('אין תשובות להצגה בהצהרה הזו.', style: context.under.copyWith(color: c.textSecondary));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        Text('מה הלקוח ענה', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
        for (final a in answers)
          Container(
            padding: context.onPhone && !a.alert ? const EdgeInsets.symmetric(vertical: Space.xs) : const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
            decoration: context.onPhone && !a.alert ? null : BoxDecoration(color: a.alert ? c.bgWarningSubtle : c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.xxs,
              children: [
                Text(a.question, style: context.meta.copyWith(color: c.textSecondary)),
                Text(a.answer, style: AppText.labelMedium.copyWith(color: a.alert ? c.textWarning : c.textPrimary)),
              ],
            ),
          ),
      ],
    );
  }
}

/// A question of the health declaration and its answer on one line, in a computer's dialog. An answer that needs a look is
/// tinted, and gives up the hairline over it.
class HealthLine extends StatelessWidget {
  const HealthLine(this.question, this.answer, {super.key, this.alert = false, this.first = false});

  final String question;

  /// Nothing written reads as "not stated".
  final String? answer;
  final bool alert;

  /// No line over it.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final said = answer?.trim() ?? '';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: alert ? 10 : 0, vertical: 10),
      decoration: alert
          ? BoxDecoration(color: c.bgWarningSubtle, borderRadius: Radii.circular(Radii.md))
          : first
          ? null
          : BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.xl,
        children: [
          Expanded(flex: 5, child: Text(question, style: AppText.bodySmall.copyWith(color: alert ? c.textWarning : c.textSecondary))),
          Expanded(
            flex: 3,
            child: Text(
              said.isEmpty ? 'לא צוינו' : said,
              textAlign: TextAlign.end,
              style: AppText.labelMedium.copyWith(color: alert ? c.textWarning : said.isEmpty ? c.textTertiary : c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
