import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/bot_journey.dart';
import '../logic/settings_format.dart';
import '../state/settings_state.dart';
import 'bot_desk.dart';
import 'bot_line_editor.dart';
import 'bot_widgets.dart';
import 'settings_frame.dart';

/// The seven steps in one row over a step's page on a computer: where this one stands, which ones still wait for somebody,
/// and one press to any of them. In a narrow card only the open step says its name.
class BotStepWay extends StatelessWidget {
  const BotStepWay({super.key, required this.current, required this.waits, required this.onOpen});

  final BotStep current;

  /// What each step still waits for, in words.
  final Map<BotStep, String> waits;
  final ValueChanged<BotStep> onOpen;

  static const double _circle = 28;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < Breakpoints.wide;
    return Semantics(
      container: true,
      label: 'שלבים',
      child: narrow
          ? Row(children: [for (final s in BotStep.values) s == current ? Expanded(child: _short(context, s)) : _short(context, s)])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final s in BotStep.values) Expanded(child: _full(context, s))],
            ),
    );
  }

  Widget _step(BuildContext context, BotStep s, Widget Function(bool lit) look) {
    final waiting = waits[s];
    final open = s == current;
    return Semantics(
      selected: open,
      child: HoverLit(
        enabled: !open,
        builder: (context, lit) => Pressable(
          onTap: open ? null : () => onOpen(s),
          borderRadius: Radii.md,
          motion: PressMotion.none,
          hoverTint: false,
          semanticLabel: ['שלב ${s.number}: ${s.title}', ?waiting].join(', '),
          builder: (_, _) => look(lit),
        ),
      ),
    );
  }

  Widget _number(BuildContext context, BotStep s) {
    final c = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        BotStepNumber(s.number, current: s == current, size: _circle),
        if (waits.containsKey(s))
          PositionedDirectional(
            top: -6,
            start: -6,
            child: Container(
              decoration: BoxDecoration(color: c.bgWarningSubtle, shape: BoxShape.circle, border: Border.all(color: c.bgSurface, width: 2)),
              child: AppGlyphIcon(AppIcons.alertCircle, size: 14, color: c.textWarning),
            ),
          ),
      ],
    );
  }

  Widget _full(BuildContext context, BotStep s) {
    final c = context.colors;
    final open = s == current;
    // The line runs between the circles: half of it belongs to each neighbour.
    Widget line(bool shown) => Expanded(child: Container(height: 1, color: shown ? c.borderDefault : Colors.transparent));
    return _step(
      context,
      s,
      (lit) => Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            Row(children: [line(s.number > 1), const SizedBox(width: 6), _number(context, s), const SizedBox(width: 6), line(s.number < BotStep.values.length)]),
            Text(
              s.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: (open ? AppText.labelSmall : AppText.caption).copyWith(color: open ? c.textBrand : lit ? c.textLink : c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _short(BuildContext context, BotStep s) {
    final c = context.colors;
    final open = s == current;
    return _step(
      context,
      s,
      (_) => Container(
        margin: const EdgeInsets.symmetric(horizontal: Space.xxs, vertical: Space.sm),
        padding: EdgeInsetsDirectional.only(end: open ? Space.md : 0),
        decoration: open ? BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.full)) : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _number(context, s),
            if (open) ...[
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: AppText.labelSmall.copyWith(color: c.textBrand)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The settings of a step on a computer. Every value changes where it stands and is saved on the spot; words, links and the
/// deposit open into their fields and are saved with a button.
class BotStepLines extends ConsumerStatefulWidget {
  const BotStepLines({super.key, required this.step, required this.data, required this.canEdit});

  final BotStep step;
  final BotPageData data;
  final bool canEdit;

  @override
  ConsumerState<BotStepLines> createState() => _BotStepLinesState();
}

class _BotStepLinesState extends ConsumerState<BotStepLines> with BotLineSaves {
  /// The lines that are open for writing.
  final _open = <String>{};

  bool get _canEdit => widget.canEdit;
  PolicySection get _policy => ref.read(policyProvider.notifier);
  Future<void> _bot(Map<String, Object?> changes) => ref.read(customerBotProvider.notifier).save(changes);
  Future<void> _project(Map<String, Object?> changes) => ref.read(projectPolicyProvider.notifier).save(changes);

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 20, children: _groups());

  List<Widget> _groups() => switch (widget.step) {
    BotStep.inquiry => _inquiry(),
    BotStep.slot => _slot(),
    BotStep.hold => _hold(),
    BotStep.formDeposit => _formDeposit(),
    BotStep.booked => [_nothingToSet()],
    BotStep.cancel => _cancel(),
    BotStep.after => _after(),
  };

  // ── the kinds of lines ──

  Widget _group(String title, List<Widget> lines) => SettingsGroup(title: title, margin: EdgeInsets.zero, children: lines);

  /// One of a short list, saved under [key].
  Widget _pick<V>(
    String key,
    String title, {
    required V saved,
    required List<(String, V)> options,
    String? Function(V)? note,
    Widget? Function(V)? noteMark,
    required Future<void> Function(V) save,
  }) {
    final value = chosen(key, saved);
    return SettingsLine(
      title: title,
      note: note?.call(value),
      noteMark: noteMark?.call(value),
      control: _canEdit
          ? SettingsSelect<V>(label: title, options: options, value: value, busy: isSaving(key), onChanged: (v) => saveLine(key, v, () => save(v)))
          : SettingsLineValue(options.firstWhere((o) => o.$2 == value).$1, strong: true),
    );
  }

  /// A number of the bot, of the choices of its wheel on a phone.
  Widget _number(String key, String title, int saved, List<int> choices, String Function(int) say, {String? note, Future<void> Function(int)? save}) => _pick<int>(
    key,
    title,
    saved: saved,
    options: [for (final v in withCurrent(choices, saved)) (say(v), v)],
    note: (_) => note,
    save: save ?? (v) => _bot({key: v}),
  );

  Widget _switch(String key, String title, bool saved, Future<void> Function(bool) save, {String? note}) => SettingsLine(
    title: title,
    note: note,
    state: isSaving(key) ? const AppSpinner() : null,
    control: _canEdit
        ? AppSwitch(value: chosen(key, saved), semanticLabel: title, onChanged: isSaving(key) ? null : (v) => saveLine(key, v, () => save(v)))
        : SettingsLineValue(saved ? 'פעיל' : 'כבוי', strong: true),
  );

  /// A link or a short text.
  Widget _words(
    String key,
    String title,
    String? saved, {
    required String note,
    required String why,
    String? hint,
    bool link = false,
    bool missing = false,
    required Future<void> Function(String) save,
  }) {
    final value = (saved ?? '').trim();
    if (_canEdit && _open.contains(key)) {
      return BotTextEditor(
        key: ValueKey(key),
        title: title,
        why: why,
        initial: value,
        hint: hint,
        link: link,
        multiline: !link,
        check: link ? linkCheck : null,
        onSave: save,
        onClose: () => setState(() => _open.remove(key)),
      );
    }
    return BotWordsLine(
      title: title,
      value: link ? shortLink(value) : value,
      note: note,
      link: link,
      missing: missing,
      onEdit: _canEdit ? () => setState(() => _open.add(key)) : null,
    );
  }

  Widget _deposits() {
    const key = 'deposits';
    const title = 'סכום המקדמה';
    final b = widget.data.bot;
    final amounts = [
      ('פגישת ייעוץ', 'depositConsultation', b.depositConsultation),
      ('קעקוע', 'depositSession', b.depositSession),
      ('טאץ׳-אפ', 'depositTouchUp', b.depositTouchUp),
    ];
    if (_canEdit && _open.contains(key)) {
      return BotAmountsEditor(
        title: title,
        why: 'השאירו ריק אם אין מקדמה.',
        amounts: amounts,
        onSave: _bot,
        onClose: () => setState(() => _open.remove(key)),
      );
    }
    final edit = _canEdit ? SettingsLineAction('שינוי', onPressed: () => setState(() => _open.add(key))) : null;
    final values = _Amounts([for (final a in amounts) (a.$1, a.$3)]);
    // Three amounts and their names do not fit beside the line's name in a narrow card.
    return MediaQuery.sizeOf(context).width < Breakpoints.wide
        ? SettingsLine(title: title, control: edit, below: Padding(padding: const EdgeInsets.only(bottom: Space.md), child: values))
        : SettingsLine(title: title, state: values, control: edit);
  }

  Widget _reminders() {
    const key = 'holdReminderHours';
    const title = 'תזכורות ללקוח';
    final b = widget.data.bot;
    final saved = chosen(key, b.holdReminderHours);
    final words = botReminderList(saved);
    return SettingsLine(
      title: title,
      note: 'נספרות מתחילת השריון, אם משהו עדיין חסר.',
      control: !_canEdit
          ? SettingsLineValue(words, strong: true)
          : SizedBox(
              width: SettingsSelect.widthOf(context),
              child: AppPopover(
                // Its far edge is the field's, inside the page's card.
                shift: _RemindersPanel.width + AppPopover.inset * 2 - SettingsSelect.widthOf(context),
                builder: (context, toggle, _) =>
                    AppSelectField(semanticLabel: '$title, $words', value: words, enabled: !isSaving(key), busy: isSaving(key), onTap: toggle),
                panel: (context, close) => _RemindersPanel(
                  current: saved,
                  holdHours: chosen('holdHours', b.holdHours),
                  onClose: close,
                  onSave: (v) {
                    close();
                    if (v.join(',') != saved.join(',')) saveLine(key, v, () => _bot({key: v}));
                  },
                ),
              ),
            ),
    );
  }

  Widget _nothingToSet() {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        AppGlyphIcon(AppIcons.info, size: 20, color: c.iconSecondary),
        Expanded(
          child: Text('אין כאן מה להגדיר: התזכורות יוצאות 3 ימים ויום לפני התור, ב־10:00.', style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
        ),
      ],
    );
  }

  // ── the steps ──

  List<Widget> _inquiry() {
    final b = widget.data.bot;
    return [
      _group('כשהלקוח משתתק', [
        _number('requestNudgeHours', 'תזכורת ללקוח אחרי', b.requestNudgeHours, [for (final h in nudgeChoices) if (h < b.requestAbandonHours) h], botHours),
        _number(
          'requestAbandonHours',
          'הבקשה נסגרת אחרי',
          b.requestAbandonHours,
          [for (final h in abandonChoices) if (h > b.requestNudgeHours) h],
          botHours,
          note: 'הלקוח יכול לחזור בכל רגע, והבוט ממשיך מאיפה שעצרו.',
        ),
      ]),
    ];
  }

  List<Widget> _slot() {
    final b = widget.data.bot;
    return [
      _group('קביעת מועד', [
        _number('bookingHorizonDays', 'מציע מועדים עד', b.bookingHorizonDays, horizonChoices, (d) => '${botDays(d)} קדימה'),
        _switch(
          'staffApprovalBeforeHold',
          'אישור צוות לפני שריון',
          b.staffApprovalBeforeHold,
          (v) => _bot({'staffApprovalBeforeHold': v}),
          note: 'כרטיס החלטה לצוות. המועד נשמר רק אחרי אישור.',
        ),
      ]),
      _group('רשימת המתנה', [
        _number('waitlistOfferMinutes', 'זמן לענות להצעה', b.waitlistOfferMinutes, waitlistOfferChoices, botMinutes, note: 'אם הלקוח לא עונה בזמן, המועד מוצע לבא בתור.'),
        _number('waitlistExpiryDays', 'לקוח נשאר ברשימה', b.waitlistExpiryDays, waitlistExpiryChoices, botDays, note: 'אחר כך הבקשה נסגרת והלקוח מקבל הודעה.'),
      ]),
    ];
  }

  List<Widget> _hold() {
    final b = widget.data.bot;
    final last = b.holdReminderHours.isEmpty ? 0 : b.holdReminderHours.last;
    return [
      _group('שריון', [
        _number('holdHours', 'המועד נשמר', b.holdHours, [for (final h in holdChoices) if (h > last) h], botHours, note: 'השעון רץ רק בשעות הפעילות, ועוצר כשהצוות בודק תשלום.'),
        _reminders(),
      ]),
    ];
  }

  List<Widget> _formDeposit() {
    final p = widget.data.policy;
    final project = widget.data.project;
    return [
      _group('הצהרת בריאות', [
        _words(
          'healthDeclarationFormUrl',
          'קישור לטופס',
          p.healthDeclarationFormUrl,
          note: 'נשלח ללקוח אחרי שהמועד נשמר.',
          why: 'נשלח ללקוח אחרי שהמועד נשמר. השאירו ריק אם אין טופס.',
          hint: 'https://',
          link: true,
          save: (v) => _policy.save(healthDeclarationFormUrl: v),
        ),
        _number(
          'healthDeclarationValidityMonths',
          'ההצהרה בתוקף',
          p.healthDeclarationValidityMonths,
          validityChoices,
          validityLabel,
          note: 'כל עוד היא בתוקף, הלקוח לא מתבקש למלא שוב.',
          save: (v) => _policy.save(healthDeclarationValidityMonths: v),
        ),
      ]),
      _group('מקדמה', [
        _deposits(),
        _words(
          'paymentInstructions',
          'איך משלמים',
          p.paymentInstructions,
          note: 'נשלח ללקוח עם סכום המקדמה.',
          why: 'נשלח ללקוח עם סכום המקדמה.',
          hint: 'לדוגמה: ביט או פייבוקס ל־050-0000000',
          missing: true,
          save: (v) => _policy.save(paymentInstructions: v),
        ),
        _pick<DepositApplication>(
          'depositApplication',
          'המקדמה יורדת',
          saved: project.depositApplication ?? DepositApplication.firstSession,
          options: const [('מהמפגש הראשון', DepositApplication.firstSession), ('מהמפגש האחרון', DepositApplication.lastSession)],
          note: (_) => 'בפרויקט של כמה מפגשים.',
          save: (v) => _project({'depositApplication': v.wire}),
        ),
        _switch(
          'depositPerSession',
          'מקדמה לכל מפגש בפרויקט',
          (project.depositPerSession ?? DepositPerSession.required) == DepositPerSession.required,
          (v) => _project({'depositPerSession': (v ? DepositPerSession.required : DepositPerSession.notRequired).wire}),
        ),
      ]),
    ];
  }

  List<Widget> _cancel() {
    final saved = widget.data.policy.cancellationCutoffHours;
    return [
      _group('ביטולים', [
        _pick<int>(
          'cancellationCutoffHours',
          'ביטול או הזזה בחינם',
          saved: saved,
          options: [for (final h in withCurrent(cancellationChoices, saved)) (h == 0 ? 'בכל שלב, בלי חיוב' : 'עד ${hoursLabel(h)} לפני', h)],
          note: (h) => h == 0 ? 'הבוט מטפל לבד בכל ביטול.' : 'קרוב יותר, הבוט מעביר לצוות והביטול עולה ללקוח את המקדמה.',
          save: (v) => _policy.save(cancellationCutoffHours: v),
        ),
      ]),
    ];
  }

  List<Widget> _after() {
    final project = widget.data.project;
    return [
      _group('החלמה וטאץ׳-אפ', [
        _number(
          'healingPeriodDays',
          'תקופת החלמה',
          project.healingPeriodDays ?? 21,
          healingChoices,
          botDays,
          note: 'בסופה הבוט בודק מה שלום הלקוח ומזמין לסשן הבא.',
          save: (v) => _project({'healingPeriodDays': v}),
        ),
        _pick<TouchUpPolicy?>(
          'touchUpPolicy',
          'טאץ׳-אפ',
          saved: project.touchUpPolicy,
          options: const [
            ('להחלטה בכל פעם', null),
            ('חינם בתוך תקופה', TouchUpPolicy.freeWithinDays),
            ('תמיד בתשלום', TouchUpPolicy.charged),
          ],
          note: (v) => v == null ? 'עד אז הבוט לא מבטיח כלום ומעביר לצוות.' : null,
          noteMark: (v) => v == null ? const StatusBadge(label: 'להחלטה', tone: StatusTone.warning, dot: false) : null,
          save: (v) => _project({
            'touchUpPolicy': v?.wire,
            if (v == TouchUpPolicy.freeWithinDays) 'touchUpFreeDays': project.touchUpFreeDays ?? 30,
          }),
        ),
        if (project.touchUpPolicy == TouchUpPolicy.freeWithinDays && !isSaving('touchUpPolicy'))
          _number(
            'touchUpFreeDays',
            'חינם עד',
            project.touchUpFreeDays ?? 30,
            touchUpDaysChoices,
            botDays,
            note: 'מהסשן האחרון.',
            save: (v) => _project({'touchUpFreeDays': v}),
          ),
      ]),
      _group('ביקורת', [
        _words(
          'reviewLink',
          'קישור לגוגל',
          widget.data.policy.reviewLink,
          note: 'נשלח שלושה ימים אחרי הסשן האחרון.',
          why: 'נשלח ללקוח שלושה ימים אחרי הסשן האחרון.',
          hint: 'https://g.page/r/…',
          link: true,
          save: (v) => _policy.save(reviewLink: v),
        ),
        _words(
          'easyReviewLink',
          'קישור קל',
          project.easyReviewLink,
          note: 'מוביל ישר לכתיבת ביקורת. אפשר להשאיר ריק.',
          why: 'קישור אחד שמוביל ישר לכתיבת ביקורת. אפשר להשאיר ריק.',
          hint: 'https://',
          link: true,
          save: (v) => _project({'easyReviewLink': v.isEmpty ? null : v}),
        ),
      ]),
    ];
  }
}

/// The deposit of each kind of appointment, its name over its amount.
class _Amounts extends StatelessWidget {
  const _Amounts(this.amounts);

  final List<(String, int?)> amounts;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Wrap(
      spacing: 28,
      runSpacing: Space.sm,
      children: [
        for (final (name, amount) in amounts)
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppText.caption.copyWith(color: c.textSecondary)),
              Text(
                amount == null ? 'בלי' : '₪${formatAmount(amount)}',
                textDirection: amount == null ? null : TextDirection.ltr,
                style: amount == null ? AppText.bodyMedium.copyWith(color: c.textSecondary) : AppText.labelLarge.copyWith(color: c.textPrimary),
              ),
            ],
          ),
      ],
    );
  }
}

/// The hold reminders, under their field: up to five, each before the hold runs out. When five are chosen the rest wait.
class _RemindersPanel extends StatefulWidget {
  const _RemindersPanel({required this.current, required this.holdHours, required this.onSave, required this.onClose});

  final List<int> current;
  final int holdHours;
  final ValueChanged<List<int>> onSave;
  final VoidCallback onClose;

  static const _most = 5;
  static const double width = 300;

  @override
  State<_RemindersPanel> createState() => _RemindersPanelState();
}

class _RemindersPanelState extends State<_RemindersPanel> {
  late final _picked = {...widget.current};

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final choices = {...reminderChoices.where((h) => h < widget.holdHours), ...widget.current}.toList()..sort();
    final full = _picked.length >= _RemindersPanel._most;
    Widget box(int h) => SizedBox(
      width: 146,
      height: 40,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppCheckbox(
          label: 'אחרי ${botHours(h)}',
          value: _picked.contains(h),
          onChanged: full && !_picked.contains(h) ? null : (on) => setState(() => on ? _picked.add(h) : _picked.remove(h)),
        ),
      ),
    );
    return SizedBox(
      width: _RemindersPanel.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            full ? 'נבחרו 5, וזה המקסימום.' : 'עד 5 תזכורות, לפני שהשריון פג אחרי ${botHours(widget.holdHours)}.',
            style: (full ? AppText.labelMedium : AppText.bodySmall).copyWith(color: full ? c.textPrimary : c.textSecondary),
          ),
          const SizedBox(height: Space.xs),
          Wrap(spacing: Space.sm, children: [for (final h in choices) box(h)]),
          const SizedBox(height: Space.sm),
          Row(
            spacing: Space.xs,
            children: [
              AppButton(label: 'שמירה', size: AppButtonSize.small, onPressed: () => widget.onSave(_picked.toList()..sort())),
              AppButton(label: 'ביטול', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: widget.onClose),
            ],
          ),
        ],
      ),
    );
  }
}
