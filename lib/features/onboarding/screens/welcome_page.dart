import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/ui.dart';
import '../state/wizard_controller.dart';
import '../widgets/info_row.dart';
import '../widgets/wizard_scaffold.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(wizardProvider.select((w) => w.joining))) {
      return WizardScaffold(
        title: 'ברוכים הבאים לצוות',
        subtitle: 'עוד כמה צעדים קצרים והיומן שלכם מוכן. זה ייקח כשתי דקות.',
        fields: const [
          InfoRow(icon: AppIcons.link, text: 'קישור לעבודות שלכם'),
          InfoRow(icon: AppIcons.clock, text: 'שעות העבודה שלכם'),
          InfoRow(icon: AppIcons.calendar, text: 'חיבור יומן גוגל (אפשר לדלג)'),
        ],
        actions: [AppButton(label: 'בואו נתחיל', expand: true, onPressed: ref.read(wizardProvider.notifier).start)],
      );
    }
    return WizardScaffold(
      title: 'ברוכים הבאים',
      subtitle: 'כמה צעדים קצרים והסטודיו מוכן לעבודה. זה ייקח כשלוש דקות.',
      fields: const [
        InfoRow(icon: AppIcons.check, text: 'אישור מספר הטלפון שלכם'),
        InfoRow(icon: AppIcons.link, text: 'קישור לעבודות שלכם'),
        InfoRow(icon: AppIcons.clock, text: 'שעות העבודה של הסטודיו'),
        InfoRow(icon: AppIcons.calendar, text: 'חיבור יומן גוגל והזמנת צוות (אפשר לדלג)'),
      ],
      actions: [AppButton(label: 'בואו נתחיל', expand: true, onPressed: ref.read(wizardProvider.notifier).start)],
    );
  }
}
