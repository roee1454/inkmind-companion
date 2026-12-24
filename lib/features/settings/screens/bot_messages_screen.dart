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
import '../widgets/bot_desk.dart';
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

  static const _title = 'כל ההודעות והתבניות';

  @override
  Widget build(BuildContext context) {
    if (context.onCard) return _desk(context);
    return BotPage(
      title: _title,
      backTo: SettingsPaths.customerBot,
      builder: (context, data, canEdit) {
        final catalog = data.catalog ?? const <BotTemplate>[];
        final staffOnly = _templates ? data.wordings?.staffOnly ?? const <WordingTemplate>[] : const <WordingTemplate>[];
        return ListView(
          padding: const EdgeInsets.only(bottom: Space.xxl),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
              child: AppSegmentedControl(
                options: ['קבועות · ${BotTextKey.values.length}', 'תבניות · ${_count(data) ?? '…'}'],
                selectedIndex: _templates ? 1 : 0,
                onChanged: (i) => setState(() => _templates = i == 1),
              ),
            ),
            BotIntro(
              _templates
                  ? 'אחרי 24 שעות שהלקוח לא כתב, וואטסאפ מאפשר לשלוח לו רק תבנית שמטא אישרה. לכל תבנית אפשר לכתוב נוסח משלכם: הוא נשלח לאישור של מטא ונכנס לשימוש רק אחרי שאושר.'
                  : _fixedIntro,
            ),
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
                title: _staffTitle,
                footer: _staffNote,
                children: [for (final t in staffOnly) staffTemplateRow(context, t, data)],
              ),
          ],
        );
      },
    );
  }

  static const _fixedIntro = 'הודעות שנשלחות כמו שהן. כל השאר הבוט מנסח בעצמו.';
  static const _templatesIntro =
      'אחרי 24 שעות שהלקוח לא כתב, וואטסאפ מאפשר לשלוח לו רק תבנית שמטא אישרה. לכל תבנית אפשר לכתוב נוסח משלכם.';
  static const _staffTitle = 'תבניות של הצוות';
  static const _staffNote = 'לא שייכות לשלב במסע הלקוח: הצוות בוחר אותן בשיחה, או שהן נשלחות אחרי פעולה של הצוות.';

  /// How many templates there are; null while unknown.
  static int? _count(BotPageData? data) => data?.wordings?.templates.length ?? data?.catalog?.length;

  // ── a computer: the messages as plain lines under the name of their step, cut into pages that fit the window ──

  Widget _desk(BuildContext context) {
    // Which kind is shown stands beside the page's name, or under it where there is no room.
    final beside = MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    Widget kinds(BotPageData? data) {
      final count = _count(data);
      return AppSegmentedControl(
        options: ['קבועות · ${BotTextKey.values.length}', count == null ? 'תבניות' : 'תבניות · $count'],
        selectedIndex: _templates ? 1 : 0,
        shrink: true,
        fit: true,
        onChanged: (i) => setState(() => _templates = i == 1),
      );
    }

    return BotPage(
      title: _title,
      backTo: SettingsPaths.customerBot,
      actions: (data) => [if (beside && data != null) kinds(data)],
      skeleton: _DeskRowsSkeleton(head: beside ? null : kinds(null)),
      builder: (context, data, canEdit) {
        final head = SettingsColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.sm,
            children: [
              if (!beside) kinds(data),
              if (!canEdit) const ReadOnlyNotice(),
              BotNote(_templates ? _templatesIntro : _fixedIntro),
            ],
          ),
        );
        if (!_templates) {
          return _pages(head, [
            for (final step in BotStep.values)
              if (step.texts.isNotEmpty)
                _DeskGroup(
                  key: ValueKey(step),
                  title: '${step.number}. ${step.title}',
                  children: [
                    for (final t in step.texts)
                      BotTextLine(
                        title: t.label,
                        text: wordingLine(data.sample.fill(data.bot.texts[t.key] ?? '')),
                        onTap: () => openBotText(context, ref, t, data, canEdit),
                      ),
                  ],
                ),
          ]);
        }
        return SectionView<WhatsAppOverview>(
          value: ref.watch(whatsappProvider),
          onRetry: ref.read(whatsappProvider.notifier).retry,
          errorTitle: 'לא הצלחנו לטעון את התבניות',
          skeleton: _DeskRowsSkeleton(head: head),
          builder: (context, line) {
            final staffOnly = data.wordings?.staffOnly ?? const <WordingTemplate>[];
            return _pages(head, [
              for (final step in BotStep.values)
                if (step.templatesIn(line.catalog).isNotEmpty)
                  _DeskGroup(
                    key: ValueKey(step),
                    title: '${step.number}. ${step.title}',
                    children: [
                      for (final t in step.templatesIn(line.catalog))
                        BotTextLine(
                          title: t.label,
                          text: templateLine(data.sentText(t)) ?? t.when,
                          end: _standing(templateBadge(t, data)),
                          onTap: () => context.push(SettingsPaths.botTemplate(t.name)),
                        ),
                    ],
                  ),
              if (staffOnly.isNotEmpty)
                _DeskGroup(
                  key: const ValueKey('staff'),
                  title: _staffTitle,
                  footer: _staffNote,
                  children: [
                    for (final t in staffOnly)
                      BotTextLine(
                        title: t.label,
                        text: templateLine(_staffText(t, data)) ?? t.when,
                        end: _standing(_staffBadge(t)),
                        onTap: () => context.push(SettingsPaths.botTemplate(t.key)),
                      ),
                  ],
                ),
            ]);
          },
        );
      },
    );
  }

  Widget _pages(Widget head, List<Widget> groups) => PagedList(
    count: groups.length,
    extent: 160,
    keyOf: (i) => groups[i].key!,
    resetKey: _templates,
    header: head,
    padding: const EdgeInsets.only(bottom: Space.sm),
    itemBuilder: (_, i) => SettingsColumn(child: groups[i]),
  );

  /// Only a template that needs somebody has a badge; one that is in order says so in quiet words.
  static Widget? _standing(Widget? badge) => badge is StatusBadge && badge.tone == StatusTone.success ? SettingsLineValue(badge.label) : badge;
}

/// The messages of one step on a computer.
class _DeskGroup extends StatelessWidget {
  const _DeskGroup({super.key, required this.title, required this.children, this.footer});

  final String title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: Space.xxs),
          child: Semantics(header: true, child: Text(title, style: AppText.labelMedium.copyWith(color: c.textSecondary))),
        ),
        for (final (i, child) in children.indexed) ...[if (i > 0) Container(height: 1, color: c.borderHair), child],
        if (footer != null) Padding(padding: const EdgeInsets.only(top: 6), child: BotNote(footer!)),
      ],
    );
  }
}

class _DeskRowsSkeleton extends StatelessWidget {
  const _DeskRowsSkeleton({this.head});

  final Widget? head;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?head,
        SettingsColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, rows) in const [1, 3, 2, 2].indexed) ...[
                Padding(padding: const EdgeInsets.only(top: 17, bottom: 5), child: AppSkeleton(width: 110.0 + i * 31 % 40, height: 12)),
                for (var r = 0; r < rows; r++) BotTextLineSkeleton(at: i * 3 + r),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// A fixed text: its name, the start of its wording, and the editor on tap.
Widget textRow(BuildContext context, WidgetRef ref, BotTextKey t, BotPageData data, bool canEdit) {
  final saved = data.bot.texts[t.key] ?? '';
  return SettingsNavRow(
    icon: AppIcons.chat,
    title: t.label,
    subtitle: data.sample.fill(saved),
    onTap: () => openBotText(context, ref, t, data, canEdit),
  );
}

/// Opens a fixed text to edit (or to read) and saves what comes back. On a computer the dialog saves it itself, and stays
/// open with the text when the save is refused.
Future<void> openBotText(BuildContext context, WidgetRef ref, BotTextKey t, BotPageData data, bool canEdit) async {
  final saved = data.bot.texts[t.key] ?? '';
  Future<void> save(String text) => ref.read(customerBotProvider.notifier).save({
    'botTexts': {t.key: text},
  });
  final desk = context.onDesk;
  final text = await showBotMessageSheet(context, text: t, saved: saved, sample: data.sample, canEdit: canEdit, onSave: desk ? save : null);
  if (text == null || text == saved.trim() || !context.mounted) return;
  if (desk) return AppToast.show(context, 'נשמר');
  await saveBotSetting(context, () => save(text));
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
Widget staffTemplateRow(BuildContext context, WordingTemplate t, BotPageData data) => SettingsNavRow(
  icon: AppIcons.mail,
  title: t.label,
  subtitle: switch (_staffText(t, data)) {
    final text? => wordingLine(text),
    null => t.when,
  },
  status: _staffBadge(t),
  onTap: () => context.push(SettingsPaths.botTemplate(t.key)),
);

/// The Hebrew text customers get for a template of the staff; null while none is approved.
String? _staffText(WordingTemplate t, BotPageData data) => switch (t.of(WordingLanguage.he).sentBody) {
  final body? => data.sample.fillWordingOf(t, WordingLanguage.he, body),
  null => null,
};

Widget _staffBadge(WordingTemplate t) =>
    wordingBadge(t) ??
    (t.of(WordingLanguage.he).sentBody == null
        ? const StatusBadge(label: 'לא אושרה', tone: StatusTone.warning, dot: false)
        : const StatusBadge(label: 'מאושרת', tone: StatusTone.success, dot: false));
