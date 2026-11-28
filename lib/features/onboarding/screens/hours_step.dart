import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../state/wizard_controller.dart';
import '../state/wizard_state.dart';
import '../widgets/wizard_scaffold.dart';
import 'onboarding_screen.dart';

class HoursStep extends ConsumerWidget {
  const HoursStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(wizardProvider);
    final notifier = ref.read(wizardProvider.notifier);
    final busy = wizard.submit.submitting;
    final problem = wizard.submit.fieldErrors['hours'];
    return WizardScaffold(
      title: 'שעות העבודה שלכם',
      subtitle: 'סמנו את הימים שבהם אתם עובדים ואת השעות.',
      number: wizard.number,
      total: wizard.total,
      onBack: notifier.back,
      fields: [
        if (problem != null) AppBanner(message: problem, tone: FeedbackTone.danger),
        ?errorBanner(wizard.submit.error),
        Column(
          children: [
            for (var d = 0; d < 7; d++)
              DayHoursRow(
                day: dayNames[d],
                active: wizard.hours[d].active,
                onToggle: (v) => notifier.setDay(d, active: v),
                from: wizard.hours[d].from,
                to: wizard.hours[d].to,
                onFromChanged: (t) => notifier.setDay(d, from: t),
                onToChanged: (t) => notifier.setDay(d, to: t),
              ),
          ],
        ),
      ],
      actions: [AppButton(label: 'המשך', expand: true, loading: busy, onPressed: busy ? null : notifier.saveHours)],
    );
  }
}
