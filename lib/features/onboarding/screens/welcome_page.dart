import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/ui.dart';
import '../state/wizard_controller.dart';
import '../state/wizard_state.dart';
import '../widgets/info_row.dart';
import '../widgets/wizard_scaffold.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(wizardProvider);
    final steps = wizard.numberedSteps;
    final hasCalendar = steps.contains(WizardStep.calendar);
    final hasInvite = steps.contains(WizardStep.invite);
    return WizardScaffold(
      title: wizard.joining ? 'ברוכים הבאים לצוות' : 'ברוכים הבאים',
      subtitle: wizard.joining
          ? (context.onPhone ? 'שתי דקות והיומן שלכם מוכן.' : 'עוד כמה צעדים קצרים והיומן שלכם מוכן. זה ייקח כשתי דקות.')
          : context.onPhone
          ? 'שלוש דקות והסטודיו מוכן לעבודה.'
          : 'כמה צעדים קצרים והסטודיו מוכן לעבודה. זה ייקח כשלוש דקות.',
      fields: [
        if (steps.contains(WizardStep.details)) const InfoRow(icon: AppIcons.check, text: 'השם ומספר הטלפון שלכם'),
        const InfoRow(icon: AppIcons.link, text: 'קישור לעבודות שלכם'),
        const InfoRow(icon: AppIcons.clock, text: 'שעות העבודה שלכם'),
        if (hasCalendar || hasInvite)
          InfoRow(
            icon: AppIcons.calendar,
            text: switch ((hasCalendar, hasInvite)) {
              (true, true) => 'חיבור יומן גוגל והזמנת צוות (אפשר לדלג)',
              (true, false) => 'חיבור יומן גוגל (אפשר לדלג)',
              _ => 'הזמנת צוות (אפשר לדלג)',
            },
          ),
      ],
      actions: [AppButton(label: 'בואו נתחיל', expand: true, onPressed: ref.read(wizardProvider.notifier).start)],
    );
  }
}
