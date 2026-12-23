import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/bot_journey.dart';
import '../settings_paths.dart';
import '../widgets/bot_preview.dart';
import '../widgets/bot_step_settings.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';
import 'bot_messages_screen.dart';

/// One step of the customer's way through the bot. On top, the settings of the step as rows; a row opens a sheet that
/// saves on its own. Then the messages the bot sends as they are in this step, and at the bottom what the customer
/// sees, filled with the settings above (read only).
class BotStepScreen extends ConsumerWidget {
  const BotStepScreen({super.key, required this.step});

  final BotStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) => BotPage(
    title: step.title,
    builder: (context, data, canEdit) {
      final next = BotStep.ofNumber(step.number + 1);
      final s = BotStepSettings(context: context, ref: ref, data: data, canEdit: canEdit);
      final hasMessages = step.texts.isNotEmpty || step.templatesIn(data.catalog ?? const []).isNotEmpty;
      return ListView(
        padding: const EdgeInsets.only(bottom: Space.xxl),
        children: [
          BotStepHeader(step: step),
          if (!canEdit) const Padding(padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0), child: ReadOnlyNotice()),
          BotIntro(step.intro),
          ...s.groupsOf(step),
          if (hasMessages)
            SettingsGroup(
              title: 'ההודעות בשלב הזה',
              footer: step.templatesIn(data.catalog ?? const []).isEmpty
                  ? 'לחיצה על הודעה פותחת אותה לעריכה.'
                  : 'לחיצה על הודעה קבועה פותחת אותה לעריכה. לתבנית וואטסאפ אפשר לכתוב נוסח חדש, והוא נכנס לשימוש אחרי שמטא מאשרת אותו.',
              children: [
                for (final t in step.texts) textRow(context, ref, t, data, canEdit),
                for (final t in step.templatesIn(data.catalog ?? const [])) templateRow(context, t, data),
              ],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: Space.xs),
                  child: SectionHeader(title: 'כך זה נראה ללקוח'),
                ),
                BotStepPreview(step: step, data: data),
              ],
            ),
          ),
          if (next != null)
            SettingsGroup(
              title: 'השלב הבא',
              children: [
                SettingsNavRow(
                  icon: next.icon,
                  title: next.title,
                  subtitle: 'שלב ${next.number} מתוך ${BotStep.values.length}',
                  onTap: () => context.pushReplacement(SettingsPaths.botStep(next.number)),
                ),
              ],
            ),
        ],
      );
    },
  );
}
