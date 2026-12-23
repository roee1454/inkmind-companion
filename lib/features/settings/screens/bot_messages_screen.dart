import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../data/settings_models.dart';
import '../data/template_wording_models.dart';
import '../logic/bot_journey.dart';
import '../logic/wording_rules.dart';
import '../settings_paths.dart';
import '../sheets/bot_sheets.dart';
import '../state/settings_state.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

/// Every message the bot sends as it is, in one place: the fixed texts (edited here) and the WhatsApp templates (each
/// opens its own page, where a new wording is written and sent to Meta), each under the step it belongs to.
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
              options: [
                'קבועות · ${BotTextKey.values.length}',
                'תבניות · ${data.wordings?.templates.length ?? data.catalog?.length ?? '…'}',
              ],
              selectedIndex: _templates ? 1 : 0,
              onChanged: (i) => setState(() => _templates = i == 1),
            ),
          ),
          BotIntro(
            _templates
                ? 'אחרי 24 שעות שהלקוח לא כתב, וואטסאפ מאפשר לשלוח לו רק תבנית שמטא אישרה. לכל תבנית אפשר לכתוב נוסח משלכם: הוא נשלח לאישור של מטא ונכנס לשימוש רק אחרי שאושר.'
                : 'הודעות שנשלחות כמו שהן. כל השאר הבוט מנסח בעצמו.',
          ),
        ],
      );
      final staffOnly = _templates ? data.wordings?.staffOnly ?? const <WordingTemplate>[] : const <WordingTemplate>[];
      final groups = [
        for (final step in BotStep.values)
          if (_templates ? step.templatesIn(catalog).isNotEmpty : step.texts.isNotEmpty)
            SettingsGroup(
              key: ValueKey(step),
              title: '${step.number}. ${step.title}',
              children: _templates
                  ? [for (final t in step.templatesIn(catalog)) templateRow(context, t, data)]
                  : [for (final t in step.texts) textRow(context, ref, t, data, canEdit)],
            ),
        if (staffOnly.isNotEmpty)
          SettingsGroup(
            key: const ValueKey('staff'),
            title: 'תבניות של הצוות',
            footer: 'לא שייכות לשלב במסע הלקוח: הצוות בוחר אותן בשיחה, או שהן נשלחות אחרי פעולה של הצוות.',
            children: [for (final t in staffOnly) staffTemplateRow(context, t, data)],
          ),
      ];
      // On a computer the groups are cut into pages that fit the window, under the switch between the two kinds.
      if (AppMotion.isWide(context)) {
        return PagedList(
          count: groups.length,
          extent: 180,
          keyOf: (i) => groups[i].key!,
          resetKey: _templates,
          header: head,
          padding: const EdgeInsets.only(bottom: Space.lg),
          itemBuilder: (_, i) => groups[i],
        );
      }
      return ListView(
        padding: const EdgeInsets.only(bottom: Space.xxl),
        children: [head, ...groups],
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

/// A template: its name, the start of the wording customers get, and where it stands at Meta. Opens its page.
Widget templateRow(BuildContext context, BotTemplate t, BotPageData data) => SettingsNavRow(
  icon: AppIcons.mail,
  title: t.label,
  subtitle: switch (data.sentText(t)) {
    final text? => wordingLine(text),
    null => t.when,
  },
  status: templateBadge(t, data),
  onTap: () => context.push(SettingsPaths.botTemplate(t.name)),
);

/// A template outside the bot's journey, which its catalog does not list: the same row, read from the wordings.
Widget staffTemplateRow(BuildContext context, WordingTemplate t, BotPageData data) {
  final he = t.of(WordingLanguage.he);
  final body = he.sentBody;
  return SettingsNavRow(
    icon: AppIcons.mail,
    title: t.label,
    subtitle: body == null ? t.when : wordingLine(data.sample.fillWordingOf(t, WordingLanguage.he, body)),
    status:
        wordingBadge(t) ??
        (body == null
            ? const StatusBadge(label: 'לא אושרה', tone: StatusTone.warning, dot: false)
            : const StatusBadge(label: 'מאושרת', tone: StatusTone.success, dot: false)),
    onTap: () => context.push(SettingsPaths.botTemplate(t.key)),
  );
}
