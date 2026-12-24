import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ui/ui.dart';
import '../state/wizard_controller.dart';
import '../widgets/wizard_scaffold.dart';

/// Setup is complete.
class AllSetPage extends ConsumerWidget {
  const AllSetPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(wizardProvider.select((w) => w.joining))) {
      return WizardScaffold(
        title: 'הכול מוכן',
        subtitle: context.explain('הפרטים שלכם נשמרו והיומן מוכן לתורים.') ?? '',
        actions: [AppButton(label: 'כניסה לאפליקציה', expand: true, onPressed: ref.read(wizardProvider.notifier).enterApp)],
      );
    }
    return WizardScaffold(
      title: 'הכול מוכן',
      subtitle: context.onPhone
          ? 'כדאי להשלים עכשיו וואטסאפ, מקדמה, בוט וטופס בריאות.'
          : 'ההגדרות החיוניות הושלמו. עוד כמה הגדרות מחכות בלוח הבקרה כדי שהכול יעבוד כמו שצריך.',
      fields: context.onPhone ? const [] : const [AppBanner(message: 'וואטסאפ, מקדמה, בוט וטופס בריאות: את אלה כדאי להשלים ראשונים.')],
      actions: [AppButton(label: 'כניסה ללוח הבקרה', expand: true, onPressed: ref.read(wizardProvider.notifier).enterApp)],
    );
  }
}

/// The server refused to finish: something required is missing.
class IncompletePage extends ConsumerWidget {
  const IncompletePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(wizardProvider);
    return WizardScaffold(
      title: 'כמעט סיימנו',
      subtitle: context.explain('לפני שנסיים צריך להשלים שלב אחד.') ?? '',
      number: wizard.total,
      total: wizard.total,
      fields: [AppBanner(message: 'לא ניתן לסיים עדיין: ${wizard.missing?.message ?? ''}', tone: FeedbackTone.danger)],
      actions: [AppButton(label: 'מעבר לשלב החסר', expand: true, onPressed: ref.read(wizardProvider.notifier).goToMissing)],
    );
  }
}
