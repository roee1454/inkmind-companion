import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/ui.dart';
import '../state/wizard_controller.dart';
import '../state/wizard_state.dart';
import '../widgets/wizard_scaffold.dart';

/// Connecting Google Calendar happens on Google's page; coming back to the app is the cue to check the answer.
class CalendarStep extends ConsumerStatefulWidget {
  const CalendarStep({super.key});

  @override
  ConsumerState<CalendarStep> createState() => _CalendarStepState();
}

class _CalendarStepState extends ConsumerState<CalendarStep> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && ref.read(wizardProvider).calendar == CalendarStatus.waiting) {
      ref.read(wizardProvider.notifier).refreshCalendar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wizard = ref.watch(wizardProvider);
    final notifier = ref.read(wizardProvider.notifier);
    final connected = wizard.calendar == CalendarStatus.connected;
    final (IntegrationStatus status, String description) = switch (wizard.calendar) {
      CalendarStatus.notConnected => (IntegrationStatus.notConnected, 'התורים מופיעים ביומן שלך'),
      CalendarStatus.waiting => (IntegrationStatus.waiting, 'ממתין לאישור בחלון של גוגל'),
      CalendarStatus.connected => (IntegrationStatus.connected, 'התורים מסונכרנים ליומן שלכם'),
      CalendarStatus.failed => (IntegrationStatus.failed, 'לא הצלחנו להתחבר'),
    };
    return WizardScaffold(
      title: 'חיבור יומן גוגל',
      subtitle: context.explain('התורים יסונכרנו ליומן שלכם אוטומטית. אפשר לדלג ולחבר אחר כך.') ?? '',
      number: wizard.number,
      total: wizard.total,
      onBack: notifier.back,
      fields: [
        IntegrationCard(
          icon: AppIcons.calendar,
          title: 'יומן גוגל',
          description: description,
          status: status,
          benefits: const ['תורים חדשים מופיעים ביומן אוטומטית', 'שינוי או ביטול מתעדכנים בזמן אמת'],
          errorMessage: wizard.calendarError,
          onAction: switch (wizard.calendar) {
            CalendarStatus.notConnected || CalendarStatus.failed => notifier.connectCalendar,
            CalendarStatus.waiting => notifier.refreshCalendar,
            CalendarStatus.connected => notifier.disconnectCalendar,
          },
        ),
      ],
      actions: [
        if (connected)
          AppButton(label: 'המשך', expand: true, onPressed: notifier.continueFromCalendar)
        else
          AppButton(label: 'דלגו לבינתיים', expand: true, style: AppButtonStyle.tertiary, onPressed: notifier.continueFromCalendar),
      ],
    );
  }
}
