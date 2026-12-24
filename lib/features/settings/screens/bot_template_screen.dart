import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/template_wording_models.dart';
import '../logic/bot_journey.dart' show templateLine;
import '../logic/settings_format.dart';
import '../logic/wording_rules.dart';
import '../settings_paths.dart';
import '../sheets/bot_sheets.dart' show BotPreviewPanel;
import '../sheets/wording_sheets.dart';
import '../state/settings_state.dart';
import '../state/template_wordings_state.dart';
import '../widgets/bot_desk.dart';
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
    final desk = context.onCard;
    final template = value.value?.of(widget.templateKey);
    final beside = MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    return SettingsPageFrame(
      title: template?.label ?? 'תבנית וואטסאפ',
      subtitle: template?.when,
      fill: true,
      actions: [if (desk && beside && template != null) _languages(shrink: true)],
      backTo: SettingsPaths.botMessages,
      body: SectionView<TemplateWordingsData>(
        value: value,
        onRetry: _wordings.retry,
        errorTitle: 'לא הצלחנו לקרוא את התבניות ממטא',
        skeleton: desk ? const _DeskSkeleton() : const FormSkeleton(fields: 3),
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
          return desk ? _deskPage(context, data, t, admin, fill, languages: !beside) : _page(context, data, t, admin, fill);
        },
      ),
    );
  }

  Widget _languages({bool shrink = false}) => AppSegmentedControl(
    options: [for (final l in WordingLanguage.values) l.label],
    selectedIndex: _language.index,
    shrink: shrink,
    onChanged: (i) => setState(() => _language = WordingLanguage.values[i]),
  );

  /// Opens one wording (the original when [w] is null) to read, and does what was chosen there.
  Future<void> _open(
    TemplateWordingsData data,
    WordingTemplate t,
    bool admin,
    String Function(String) fill, {
    required String title,
    required String body,
    TemplateWording? w,
  }) async {
    final lang = t.of(_language);
    final canWrite = admin && data.canSubmit && lang.waiting == null;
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

  static String _writeLabel(TemplateLanguage lang) => lang.sentBody == null ? 'כתיבת נוסח' : 'כתיבת נוסח חדש';
  static String _writeNote(TemplateLanguage lang) => lang.sentBody == null
      ? 'הנוסח נשלח לאישור של מטא. אחרי האישור התבנית נשלחת בנוסח הזה.'
      : 'הנוסח נשלח לאישור של מטא. עד שהוא מאושר, הלקוחות ממשיכים לקבל את הנוסח הנוכחי.';
  static String _usedNote(TemplateWording? used) => used != null
      ? 'נוסח שנכתב כאן ואושר במטא${used.decidedAt == null ? '' : ' ב-${dayMonth(used.decidedAt!.toLocal())}'}.'
      : 'הנוסח שהתבנית אושרה איתו במטא.';

  /// On a computer: what customers get now and the new wording beside each other, and the wordings to go back to under them.
  Widget _deskPage(
    BuildContext context,
    TemplateWordingsData data,
    WordingTemplate t,
    bool admin,
    String Function(String) fill, {
    required bool languages,
  }) {
    final lang = t.of(_language);
    final used = lang.inUse;
    final original = lang.originalBody;
    return SettingsForm(
      children: [
        if (languages) Align(alignment: AlignmentDirectional.centerStart, child: _languages(shrink: true)),
        BotTwoParts(
          first: _DeskPart(
            title: 'מה הלקוח מקבל עכשיו',
            children: [
              if (lang.sentBody case final body?) ...[
                _bubble(fill(body), used != null ? 'הנוסח שלכם' : 'הנוסח המקורי'),
                BotNote(_usedNote(used)),
              ] else
                AppBanner(
                  title: 'אין נוסח מאושר',
                  message: t.step == null
                      ? 'אי אפשר לשלוח אותה מהשיחה.'
                      : _language == WordingLanguage.en
                      ? 'לקוח שהשיחה איתו באנגלית לא יקבל אותה, והצוות מקבל התראה במקומה.'
                      : 'עד שיהיה, הבוט לא יכול לשלוח אותה אחרי 24 שעות שקט, והצוות מקבל התראה במקומה.',
                  tone: FeedbackTone.warning,
                ),
            ],
          ),
          second: _deskNew(data, t, lang, admin, fill),
        ),
        if (lang.others.isNotEmpty || (used != null && original != null))
          SettingsGroup(
            title: 'נוסחים נוספים',
            margin: EdgeInsets.zero,
            footer: admin ? 'לחיצה על נוסח מאושר מאפשרת לחזור אליו בלי אישור נוסף.' : null,
            children: [
              if (used != null && original != null)
                BotTextLine(
                  title: 'הנוסח המקורי',
                  text: templateLine(fill(original))!,
                  end: lang.originalApproved ? null : const StatusBadge(label: 'לא מאושר', tone: StatusTone.warning, dot: false),
                  onTap: () => _open(data, t, admin, fill, title: 'הנוסח המקורי', body: original),
                ),
              for (final w in lang.others)
                BotTextLine(
                  title: wordingTitle(w),
                  text: templateLine(fill(w.body))!,
                  // The name says that it is approved; only what is wrong with one has a badge.
                  end: w.state == WordingState.approved ? null : _stateBadge(w.state),
                  onTap: () => _open(data, t, admin, fill, title: wordingTitle(w), body: w.body, w: w),
                ),
            ],
          ),
      ],
    );
  }

  /// The new wording: the way to write one, or where the one that was sent stands.
  Widget _deskNew(TemplateWordingsData data, WordingTemplate t, TemplateLanguage lang, bool admin, String Function(String) fill) {
    final waiting = lang.waiting;
    final turnedDown = waiting == null ? lang.turnedDown : null;
    final current = lang.sentBody == null ? null : 'הלקוחות ממשיכים לקבל את הנוסח הנוכחי.';
    Widget? delete(TemplateWording w, String label) => !admin
        ? null
        : AppButton(label: label, style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: _busy ? null : () => _delete(w));
    final lock = !admin
        ? const BotNote('רק בעלים ומנהלים יכולים לשלוח נוסח חדש לאישור.')
        : !data.canSubmit
        ? const AppBanner(
            title: 'אי אפשר לשלוח מכאן נוסח חדש',
            message: 'החיבור לחשבון העסקי של וואטסאפ לא הושלם בשרת (חסר מזהה החשבון העסקי).',
            tone: FeedbackTone.warning,
          )
        : null;
    return _DeskPart(
      title: 'נוסח חדש',
      badge: waiting != null
          ? const StatusBadge(label: 'ממתין למטא', tone: StatusTone.info, dot: false)
          : turnedDown == null
          ? null
          : turnedDown.state == WordingState.marketing
          ? const StatusBadge(label: 'סווג כשיווקי', tone: StatusTone.warning, dot: false)
          : const StatusBadge(label: 'לא אושר', tone: StatusTone.danger, dot: false),
      children: waiting != null
          ? [
              _bubble(fill(waiting.body), 'ממתין לאישור'),
              BotNote(
                '${wordingDates(waiting)}. התשובה מגיעה בדרך כלל תוך כמה דקות, ולפעמים עד יום. '
                '${current == null ? 'תגיע' : 'עד אז $current ותגיע'} התראה כשמטא תענה.',
              ),
              ?delete(waiting, 'ביטול הבקשה'),
            ]
          : turnedDown != null
          ? [
              _bubble(fill(turnedDown.body), 'הנוסח שנשלח למטא'),
              WordingRefusal(turnedDown),
              if (current != null) BotNote(current),
              if (admin)
                Row(
                  spacing: Space.xs,
                  children: [
                    if (lock == null) AppButton(label: 'ניסוח מחדש', icon: AppIcons.edit, onPressed: _busy ? null : () => _write(t, fill, turnedDown.body)),
                    ?delete(turnedDown, 'מחיקה'),
                  ],
                ),
              if (admin && lock != null) lock,
            ]
          : lock != null
          ? [lock]
          : [
              // The sheet that opens says when the new wording takes over.
              if (!context.onPhone) BotNote(_writeNote(lang)),
              AppButton(label: _writeLabel(lang), icon: AppIcons.edit, onPressed: _busy ? null : () => _write(t, fill, lang.draft)),
            ],
    );
  }

  static Widget _bubble(String text, String label) => BotPreviewPanel(
    children: [MessageBubble(text: text, sender: MessageSender.bot, senderLabel: label, time: '10:00')],
  );

  Widget _page(BuildContext context, TemplateWordingsData data, WordingTemplate t, bool admin, String Function(String) fill) {
    final c = context.colors;
    final lang = t.of(_language);
    final waiting = lang.waiting;
    final turnedDown = waiting == null ? lang.turnedDown : null;
    final canWrite = admin && data.canSubmit && waiting == null;
    final used = lang.inUse;

    Widget bubble(String body, String label) => _bubble(fill(body), label);
    Widget small(String text) => Text(text, style: context.under.copyWith(color: c.textSecondary));

    Future<void> open(String title, String body, TemplateWording? w) => _open(data, t, admin, fill, title: title, body: body, w: w);

    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        BotIntro(t.when),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          child: _languages(),
        ),
        _Block(
          title: 'מה הלקוח מקבל עכשיו',
          children: [
            if (lang.sentBody case final body?) ...[
              bubble(body, used != null ? 'הנוסח שלכם' : 'הנוסח המקורי'),
              small(_usedNote(used)),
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
                  label: _writeLabel(lang),
                  icon: AppIcons.edit,
                  expand: true,
                  onPressed: _busy ? null : () => _write(t, fill, lang.draft),
                ),
                small(_writeNote(lang)),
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

/// A part of the page on a computer: its name, where it stands, and what is in it.
class _DeskPart extends StatelessWidget {
  const _DeskPart({required this.title, this.badge, required this.children});

  final String title;
  final Widget? badge;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      Row(children: [Flexible(child: SizedBox(height: 32, child: Align(alignment: AlignmentDirectional.centerStart, widthFactor: 1, child: Semantics(header: true, child: Text(title, style: AppText.titleSmall.copyWith(color: context.colors.textBrand)))))), if (badge != null) ...[const SizedBox(width: 10), badge!]]),
      for (final child in children) child is AppButton || child is Row ? child : SizedBox(width: double.infinity, child: child),
    ],
  );
}

class _DeskSkeleton extends StatelessWidget {
  const _DeskSkeleton();

  @override
  Widget build(BuildContext context) => const SettingsForm(
    children: [
      BotTwoParts(
        first: _DeskPart(title: 'מה הלקוח מקבל עכשיו', children: [AppSkeleton(height: 200, radius: Radii.inner), AppSkeleton(width: 190, height: 12)]),
        second: _DeskPart(title: 'נוסח חדש', children: [AppSkeleton(height: 12), AppSkeleton(width: 170, height: 12), AppSkeleton(width: 170, height: 44, radius: 22)]),
      ),
    ],
  );
}
