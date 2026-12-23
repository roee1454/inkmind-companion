import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../data/settings_models.dart';
import '../logic/bot_journey.dart';
import '../settings_paths.dart';
import '../sheets/bot_sheets.dart';
import '../state/settings_state.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

/// Every message the bot sends as it is, in one place: the fixed texts (editable) and the WhatsApp templates (read
/// only), each under the step it belongs to.
class BotMessagesScreen extends ConsumerStatefulWidget {
  const BotMessagesScreen({super.key});

  @override
  ConsumerState<BotMessagesScreen> createState() => _BotMessagesScreenState();
}

class _BotMessagesScreenState extends ConsumerState<BotMessagesScreen> {
  var _templates = false;

  @override
  Widget build(BuildContext context) => BotPage(
    title: 'כל ההודעות והתבניות',
    backTo: SettingsPaths.customerBot,
    builder: (context, data, canEdit) {
      final catalog = data.catalog ?? const <BotTemplate>[];
      // Which kind is shown, and what that kind is, over the steps.
      final head = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
            child: AppSegmentedControl(
              options: ['קבועות · ${BotTextKey.values.length}', 'תבניות · ${data.catalog?.length ?? '…'}'],
              selectedIndex: _templates ? 1 : 0,
              onChanged: (i) => setState(() => _templates = i == 1),
            ),
          ),
          BotIntro(
            _templates
                ? 'אחרי 24 שעות שהלקוח לא כתב, וואטסאפ מאפשר לשלוח לו רק תבנית שמטא אישרה. התבניות לקריאה בלבד: שינוי נוסח עובר אישור מחדש.'
                : 'הודעות שנשלחות כמו שהן. כל השאר הבוט מנסח בעצמו.',
          ),
        ],
      );
      final steps = [
        for (final step in BotStep.values)
          if (_templates ? step.templatesIn(catalog).isNotEmpty : step.texts.isNotEmpty) step,
      ];
      Widget group(BotStep step) => SettingsGroup(
        title: '${step.number}. ${step.title}',
        children: _templates
            ? [for (final t in step.templatesIn(catalog)) templateRow(context, t, data)]
            : [for (final t in step.texts) textRow(context, ref, t, data, canEdit)],
      );
      // On a computer the steps are cut into pages that fit the window, under the switch between the two kinds.
      if (AppMotion.isWide(context)) {
        return PagedList(
          count: steps.length,
          extent: 180,
          keyOf: (i) => steps[i],
          resetKey: _templates,
          header: head,
          padding: const EdgeInsets.only(bottom: Space.lg),
          itemBuilder: (_, i) => group(steps[i]),
        );
      }
      return ListView(
        padding: const EdgeInsets.only(bottom: Space.xxl),
        children: [head, for (final step in steps) group(step)],
      );
    },
  );
}

/// A fixed text: its name, the start of its wording, and the editor on tap.
Widget textRow(BuildContext context, WidgetRef ref, BotTextKey t, BotPageData data, bool canEdit) {
  final saved = data.bot.texts[t.key] ?? '';
  return SettingsNavRow(
    icon: AppIcons.chat,
    title: t.label,
    subtitle: data.sample.fill(saved),
    onTap: () async {
      final text = await showBotMessageSheet(context, text: t, saved: saved, sample: data.sample, canEdit: canEdit);
      if (text == null || text == saved.trim() || !context.mounted) return;
      await saveBotSetting(
        context,
        () => ref.read(customerBotProvider.notifier).save({
          'botTexts': {t.key: text},
        }),
      );
    },
  );
}

/// A template: its name, the start of its approved wording, and whether Meta approved it.
Widget templateRow(BuildContext context, BotTemplate t, BotPageData data) {
  final approved = data.templates == null ? null : t.approvedIn(data.templates!);
  return SettingsNavRow(
    icon: AppIcons.mail,
    title: t.label,
    subtitle: approved == null ? t.when : data.sample.fillTemplate(t, approved.bodyText),
    status: templateBadge(t, data.templates),
    onTap: () => showBotTemplateSheet(context, template: t, approved: approved, sample: data.sample),
  );
}
