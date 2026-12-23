import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/template_wording_models.dart';
import '../logic/settings_format.dart';
import '../logic/wording_rules.dart';
import '../settings_paths.dart';
import '../sheets/bot_sheets.dart' show BotPreviewPanel;
import '../sheets/wording_sheets.dart';
import '../state/settings_state.dart';
import '../state/template_wordings_state.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

/// One WhatsApp template: the wording customers get now, a new wording on its way through Meta, and the wordings to go
/// back to. An owner or an admin writes a new wording here; it replaces the one in use only once Meta approves it.
class BotTemplateScreen extends ConsumerStatefulWidget {
  const BotTemplateScreen({super.key, required this.templateKey});

  /// The template's name in the server's catalog (`hold_reminder`).
  final String templateKey;

  @override
  ConsumerState<BotTemplateScreen> createState() => _BotTemplateScreenState();
}

class _BotTemplateScreenState extends ConsumerState<BotTemplateScreen> {
  var _language = WordingLanguage.he;
  var _busy = false;

  TemplateWordingsSection get _wordings => ref.read(templateWordingsProvider.notifier);

  /// Runs a change and says how it went; a refusal shows the server's words.
  Future<void> _run(Future<void> Function() action, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) AppToast.show(context, done);
    } on AppError catch (e) {
      if (mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _write(WordingTemplate t, String Function(String) fill, String from) async {
    final sent = await showWordingEditorSheet(
      context,
      template: t,
      language: _language,
      initial: from,
      replaces: t.of(_language).sentBody != null,
      preview: fill,
      onSubmit: (body) => _wordings.submit(templateKey: t.key, language: _language, body: body),
    );
    if (sent == true && mounted) AppToast.show(context, 'הנוסח נשלח לאישור של מטא');
  }

  Future<void> _delete(TemplateWording w) async {
    final waiting = w.state == WordingState.waiting;
    final ok = await showAppDialog(
      context,
      title: waiting ? 'לבטל את הבקשה?' : 'למחוק את הנוסח?',
      body: waiting
          ? 'הנוסח יוסר מהבדיקה של מטא. הלקוחות ממשיכים לקבל את הנוסח הנוכחי.'
          : w.inUse
          ? 'הנוסח יימחק כאן ובמטא, והלקוחות יחזרו לקבל את הנוסח המקורי.'
          : 'הנוסח יימחק כאן ובמטא. אי אפשר לשחזר אותו, אבל אפשר לשלוח נוסח חדש.',
      confirmLabel: waiting ? 'ביטול הבקשה' : 'מחיקה',
      cancelLabel: 'חזרה',
      destructive: true,
    );
    if (ok != true) return;
    await _run(() => _wordings.withdraw(w.id), waiting ? 'הבקשה בוטלה' : 'הנוסח נמחק');
  }

  Future<void> _use(WordingTemplate t, TemplateWording? w) => _run(
    () => _wordings.use(templateKey: t.key, language: _language, wordingId: w?.id),
    w == null ? 'הלקוחות מקבלים שוב את הנוסח המקורי' : 'הנוסח הזה נשלח ללקוחות מעכשיו',
  );

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(templateWordingsProvider);
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    final sample = watchBotPage(ref).value?.sample;
    return SettingsPageFrame(
      title: value.value?.of(widget.templateKey)?.label ?? 'תבנית וואטסאפ',
      backTo: SettingsPaths.botMessages,
      body: SectionView<TemplateWordingsData>(
        value: value,
        onRetry: _wordings.retry,
        errorTitle: 'לא הצלחנו לקרוא את התבניות ממטא',
        skeleton: const FormSkeleton(fields: 3),
        builder: (context, data) {
          final t = data.of(widget.templateKey);
          if (t == null) {
            return Center(
              child: AppEmptyState(
                icon: AppIcons.mail,
                title: 'התבנית לא נמצאה',
                description: 'ייתכן שהיא הוסרה מהמערכת. כל התבניות נמצאות ברשימה.',
                actionLabel: 'לכל התבניות',
                onAction: () => goBack(context, fallback: SettingsPaths.botMessages),
              ),
            );
          }
          String fill(String body) =>
              sample?.fillWordingOf(t, _language, body) ??
              fillWording(body, {for (final v in t.variables) v.key: v.example(_language)});
          return _page(context, data, t, admin, fill);
        },
      ),
    );
  }

  Widget _page(BuildContext context, TemplateWordingsData data, WordingTemplate t, bool admin, String Function(String) fill) {
    final c = context.colors;
    final lang = t.of(_language);
    final waiting = lang.waiting;
    final turnedDown = waiting == null ? lang.turnedDown : null;
    final canWrite = admin && data.canSubmit && waiting == null;
    final used = lang.inUse;

    Widget bubble(String body, String label) => BotPreviewPanel(
      children: [MessageBubble(text: fill(body), sender: MessageSender.bot, senderLabel: label, time: '10:00')],
    );
    Widget small(String text) => Text(text, style: AppText.bodySmall.copyWith(color: c.textSecondary));

    Future<void> open(String title, String body, TemplateWording? w) async {
      final action = await showWordingSheet(
        context,
        title: title,
        text: fill(body),
        wording: w,
        actions: [
          if (admin && (w == null ? lang.originalApproved : w.state == WordingState.approved)) WordingAction.use,
          if (canWrite && w != null && w.state != WordingState.approved) WordingAction.rewrite,
          if (admin && w != null) WordingAction.delete,
        ],
      );
      if (!mounted) return;
      switch (action) {
        case WordingAction.use:
          await _use(t, w);
        case WordingAction.rewrite:
          await _write(t, fill, body);
        case WordingAction.delete:
          await _delete(w!);
        case null:
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        BotIntro(t.when),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          child: AppSegmentedControl(
            options: [for (final l in WordingLanguage.values) l.label],
            selectedIndex: _language.index,
            onChanged: (i) => setState(() => _language = WordingLanguage.values[i]),
          ),
        ),
        _Block(
          title: 'מה הלקוח מקבל עכשיו',
          children: [
            if (lang.sentBody case final body?) ...[
              bubble(body, used != null ? 'הנוסח שלכם' : 'הנוסח המקורי'),
              small(
                used != null
                    ? 'נוסח שנכתב כאן ואושר במטא${used.decidedAt == null ? '' : ' ב-${dayMonth(used.decidedAt!.toLocal())}'}.'
                    : 'הנוסח שהתבנית אושרה איתו במטא.',
              ),
            ] else
              AppBanner(
                message: t.step == null
                    ? 'לתבנית אין נוסח מאושר במטא${_language == WordingLanguage.en ? ' באנגלית' : ''}, ולכן אי אפשר לשלוח אותה מהשיחה.'
                    : _language == WordingLanguage.en
                    ? 'לתבנית אין נוסח מאושר באנגלית. לקוח שהשיחה איתו באנגלית לא יקבל אותה, והצוות מקבל התראה במקומה.'
                    : 'לתבנית אין נוסח מאושר במטא. עד שיהיה, הבוט לא יכול לשלוח אותה אחרי 24 שעות שקט, והצוות מקבל התראה במקומה.',
                tone: FeedbackTone.warning,
              ),
          ],
        ),
        if (waiting != null)
          _Block(
            title: 'נוסח חדש, ממתין לאישור של מטא',
            children: [
              bubble(waiting.body, 'ממתין לאישור'),
              small(
                '${wordingDates(waiting)}. התשובה מגיעה בדרך כלל תוך כמה דקות, ולפעמים עד יום. '
                'עד אז הלקוחות ממשיכים לקבל את הנוסח שלמעלה, ותגיע התראה כשמטא תענה.',
              ),
              if (admin)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppButton(
                    label: 'ביטול הבקשה',
                    style: AppButtonStyle.tertiary,
                    size: AppButtonSize.small,
                    onPressed: _busy ? null : () => _delete(waiting),
                  ),
                ),
            ],
          ),
        if (turnedDown != null)
          _Block(
            title: 'הנוסח החדש לא נכנס לשימוש',
            children: [
              AppBanner(
                message: '${wordingNote(turnedDown)} הלקוחות ממשיכים לקבל את הנוסח שלמעלה.',
                tone: turnedDown.state == WordingState.rejected ? FeedbackTone.danger : FeedbackTone.warning,
              ),
              bubble(turnedDown.body, 'הנוסח שנשלח למטא'),
              if (admin)
                Row(
                  spacing: Space.sm,
                  children: [
                    if (canWrite)
                      Expanded(
                        child: AppButton(
                          label: 'ניסוח מחדש',
                          icon: AppIcons.edit,
                          expand: true,
                          onPressed: _busy ? null : () => _write(t, fill, turnedDown.body),
                        ),
                      ),
                    AppButton(
                      label: 'מחיקה',
                      style: AppButtonStyle.tertiary,
                      onPressed: _busy ? null : () => _delete(turnedDown),
                    ),
                  ],
                ),
            ],
          ),
        if (!admin)
          const Padding(
            padding: EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
            child: AppBanner(message: 'רק בעלים ומנהלים יכולים לשלוח נוסח חדש לאישור.', tone: FeedbackTone.neutral),
          )
        else if (!data.canSubmit)
          const Padding(
            padding: EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
            child: AppBanner(
              message: 'אי אפשר לשלוח מכאן נוסח חדש: החיבור לחשבון העסקי של וואטסאפ לא הושלם בשרת (חסר מזהה החשבון העסקי).',
              tone: FeedbackTone.warning,
            ),
          )
        else if (waiting == null && turnedDown == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.sm,
              children: [
                AppButton(
                  label: lang.sentBody == null ? 'כתיבת נוסח' : 'כתיבת נוסח חדש',
                  icon: AppIcons.edit,
                  expand: true,
                  onPressed: _busy ? null : () => _write(t, fill, lang.draft),
                ),
                small(
                  lang.sentBody == null
                      ? 'הנוסח נשלח לאישור של מטא. אחרי האישור התבנית נשלחת בנוסח הזה.'
                      : 'הנוסח נשלח לאישור של מטא. עד שהוא מאושר, הלקוחות ממשיכים לקבל את הנוסח הנוכחי.',
                ),
              ],
            ),
          ),
        if (lang.others.isNotEmpty || (used != null && lang.originalBody != null))
          SettingsGroup(
            title: 'נוסחים נוספים',
            footer: admin ? 'לחיצה על נוסח מאושר מאפשרת לחזור אליו בלי אישור נוסף.' : null,
            children: [
              if (used != null && lang.originalBody != null)
                SettingsNavRow(
                  icon: AppIcons.mail,
                  title: 'הנוסח המקורי',
                  subtitle: wordingLine(fill(lang.originalBody!)),
                  status: lang.originalApproved ? null : const StatusBadge(label: 'לא מאושר', tone: StatusTone.warning, dot: false),
                  onTap: () => open('הנוסח המקורי', lang.originalBody!, null),
                ),
              for (final w in lang.others)
                SettingsNavRow(
                  icon: AppIcons.mail,
                  title: wordingTitle(w),
                  subtitle: wordingLine(fill(w.body)),
                  status: _stateBadge(w.state),
                  onTap: () => open(wordingTitle(w), w.body, w),
                ),
            ],
          ),
      ],
    );
  }
}

Widget? _stateBadge(WordingState s) => switch (s) {
  WordingState.approved => const StatusBadge(label: 'מאושר', tone: StatusTone.success, dot: false),
  WordingState.rejected => const StatusBadge(label: 'לא אושר', tone: StatusTone.danger, dot: false),
  WordingState.marketing => const StatusBadge(label: 'שיווקי', tone: StatusTone.warning, dot: false),
  WordingState.stopped => const StatusBadge(label: 'נעצר', tone: StatusTone.neutral, dot: false),
  WordingState.waiting => null,
};

/// A part of the page under its own heading, at the page's margins.
class _Block extends StatelessWidget {
  const _Block({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [SectionHeader(title: title), ...children],
    ),
  );
}
