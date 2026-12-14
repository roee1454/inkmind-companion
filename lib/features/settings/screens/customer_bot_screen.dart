import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../logic/customer_bot_format.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';

/// "בוט לקוחות": the settings of the new WhatsApp bot engine. Which engine answers, how free it is, when it may write,
/// the waits and reminders, the deposit per kind of appointment, and the fixed texts customers get.
/// The old assistant's page stays until the old engine is switched off.
class CustomerBotScreen extends ConsumerWidget {
  const CustomerBotScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'בוט לקוחות',
      body: SectionView<CustomerBotSettings>(
        value: ref.watch(customerBotProvider),
        onRetry: ref.read(customerBotProvider.notifier).retry,
        skeleton: const FormSkeleton(fields: 5),
        builder: (context, bot) => CustomerBotForm(bot: bot, canEdit: admin),
      ),
    );
  }
}

class CustomerBotForm extends ConsumerStatefulWidget {
  const CustomerBotForm({super.key, required this.bot, required this.canEdit});

  final CustomerBotSettings bot;
  final bool canEdit;

  @override
  ConsumerState<CustomerBotForm> createState() => _CustomerBotFormState();
}

class _CustomerBotFormState extends ConsumerState<CustomerBotForm>
    with SubmitMixin {
  late BotEngine _engine = _saved.engine;
  late BotLevel _level = _saved.level;
  late BotScheduleMode _mode = _saved.scheduleMode;
  late List<BotWindow> _windows = [..._saved.activeHours];
  late bool _approval = _saved.staffApprovalBeforeHold;

  late final Map<String, TextEditingController> _numbers = {
    for (final f in botTimingFields)
      f.key: TextEditingController(text: '${f.read(_saved)}'),
  };
  late final _reminders = TextEditingController(
    text: _saved.holdReminderHours.join(', '),
  );
  late final Map<String, TextEditingController> _deposits = {
    for (final d in botDepositFields)
      d.key: TextEditingController(text: d.read(_saved)?.toString() ?? ''),
  };
  late final Map<String, TextEditingController> _texts = {
    for (final t in BotTextKey.values)
      t.key: TextEditingController(text: _saved.texts[t.key] ?? ''),
  };

  CustomerBotSettings get _saved => widget.bot;

  @override
  void dispose() {
    for (final c in [
      ..._numbers.values,
      _reminders,
      ..._deposits.values,
      ..._texts.values,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── what changed ──

  Map<String, Object?> _changes() {
    final out = <String, Object?>{};
    if (_engine != _saved.engine) out['botEngine'] = _engine.wire;
    if (_level != _saved.level) out['botLevel'] = _level.wire;
    if (_mode != _saved.scheduleMode) out['botScheduleMode'] = _mode.wire;
    if (!_sameWindows(_windows, _saved.activeHours))
      out['botActiveHours'] = [
        for (final w in _sortedWindows(_windows)) w.toJson(),
      ];
    if (_approval != _saved.staffApprovalBeforeHold)
      out['staffApprovalBeforeHold'] = _approval;
    for (final f in botTimingFields) {
      final v = parseWhole(_numbers[f.key]!.text);
      if (v != null && v != f.read(_saved)) out[f.key] = v;
    }
    final reminders = parseHourList(_reminders.text);
    if (reminders != null && !_sameInts(reminders, _saved.holdReminderHours))
      out['holdReminderHours'] = reminders;
    for (final d in botDepositFields) {
      final text = _deposits[d.key]!.text.trim();
      final v = text.isEmpty ? null : parseWhole(text);
      if ((text.isEmpty || v != null) && v != d.read(_saved)) out[d.key] = v;
    }
    final texts = <String, String>{
      for (final t in BotTextKey.values)
        if (_texts[t.key]!.text.trim().isNotEmpty &&
            _texts[t.key]!.text.trim() != (_saved.texts[t.key] ?? '').trim())
          t.key: _texts[t.key]!.text.trim(),
    };
    if (texts.isNotEmpty) out['botTexts'] = texts;
    return out;
  }

  bool get _dirty {
    if (_changes().isNotEmpty) return true;
    // An entry that does not parse is still a change the person has to hear about when they press save.
    final reminders = parseHourList(_reminders.text);
    return reminders == null ||
        botTimingFields.any((f) => parseWhole(_numbers[f.key]!.text) == null) ||
        _texts.values.any((c) => c.text.trim().isEmpty);
  }

  // ── checks ──

  Map<String, String?> _checks() {
    final out = <String, String?>{};
    final values = <String, int>{};
    for (final f in botTimingFields) {
      final v = parseWhole(_numbers[f.key]!.text);
      if (v != null) values[f.key] = v;
      out[f.key] = v == null || v < f.min || v > f.max
          ? 'נא להזין מספר בין ${f.min} ל-${f.max}'
          : null;
    }
    final reminders = parseHourList(_reminders.text);
    final hold = values['holdHours'] ?? _saved.holdHours;
    out['holdReminderHours'] = reminders == null
        ? 'נא להזין מספרי שעות מופרדים בפסיקים'
        : reminders.length > 5
        ? 'אפשר עד 5 תזכורות'
        : reminders.any((h) => h < 1 || h > 336)
        ? 'כל תזכורת היא בין 1 ל-336 שעות'
        : reminders.any((h) => h >= hold)
        ? 'התזכורות צריכות לצאת לפני שהשריון פג'
        : null;
    if (out['requestNudgeHours'] == null &&
        out['requestAbandonHours'] == null) {
      final nudge = values['requestNudgeHours'] ?? _saved.requestNudgeHours;
      final abandon =
          values['requestAbandonHours'] ?? _saved.requestAbandonHours;
      if (nudge >= abandon)
        out['requestNudgeHours'] = 'התזכורת ללקוח צריכה לצאת לפני שהבקשה ננטשת';
    }
    for (final d in botDepositFields) {
      final text = _deposits[d.key]!.text.trim();
      final v = parseWhole(text);
      out[d.key] = text.isEmpty || (v != null && v >= 1 && v <= 100000)
          ? null
          : 'נא להזין סכום בין 1 ל-100,000, או להשאיר ריק';
    }
    if (_mode == BotScheduleMode.customHours) {
      out['hours'] = _windows.any((w) => w.start.compareTo(w.end) >= 0)
          ? 'שעת ההתחלה צריכה להיות לפני שעת הסיום'
          : null;
    }
    for (final t in BotTextKey.values) {
      final text = _texts[t.key]!.text;
      final unknown = unknownPlaceholders(text, t.placeholders);
      out['text.${t.key}'] = text.trim().isEmpty
          ? 'הטקסט לא יכול להישאר ריק'
          : unknown.isNotEmpty
          ? 'המשתנה {${unknown.first}} לא קיים בטקסט הזה, והלקוח לא יראה אותו'
          : null;
    }
    return out;
  }

  Future<void> _save() async {
    if (_engine != _saved.engine) {
      final ok = await showAppDialog(
        context,
        title: _engine == BotEngine.machines
            ? 'להעביר לבוט החדש?'
            : 'לחזור לעוזר הישן?',
        body: _engine == BotEngine.machines
            ? 'מרגע השמירה הבוט החדש עונה ללקוחות בוואטסאפ במקום העוזר החכם הישן. הרמה והשעות שבדף הזה קובעות מתי הוא כותב.'
            : 'מרגע השמירה העוזר החכם הישן עונה ללקוחות, והגדרות הדף הזה לא משפיעות עליהם.',
        confirmLabel: 'להמשיך',
        cancelLabel: 'ביטול',
      );
      if (ok != true || !mounted) return;
    }
    final changes = _changes();
    await send(
      _checks(),
      () => ref.read(customerBotProvider.notifier).save(changes),
      done: 'הגדרות בוט הלקוחות נשמרו',
    );
  }

  // ── pieces ──

  Widget _numberField(BotTimingField f, bool enabled) => AppTextField(
    label: f.label,
    helper: f.helper,
    controller: _numbers[f.key],
    enabled: enabled,
    ltr: true,
    keyboardType: TextInputType.number,
    errorText: fieldError(f.key),
    onChanged: (_) {
      clearError(f.key);
      setState(() {});
    },
  );

  @override
  Widget build(BuildContext context) {
    final enabled = widget.canEdit && !busy;
    final c = context.colors;
    return SettingsForm(
      readOnly: !widget.canEdit,
      dirty: _dirty,
      busy: busy,
      onSave: widget.canEdit ? _save : null,
      children: [
        ?errorBanner,
        FormSection(
          title: 'מי עונה ללקוחות',
          children: [
            AppSegmentedControl(
              options: const ['העוזר הישן', 'הבוט החדש'],
              selectedIndex: _engine == BotEngine.machines ? 1 : 0,
              onChanged: enabled
                  ? (i) => setState(
                      () => _engine = i == 1
                          ? BotEngine.machines
                          : BotEngine.legacy,
                    )
                  : (_) {},
            ),
            Text(
              _engine == BotEngine.machines
                  ? 'הבוט החדש מנהל בקשות הזמנה, שריונים, מקדמות והצהרות בריאות, ומעביר לצוות כרטיסי החלטה.'
                  : 'העוזר החכם הישן ממשיך לענות כרגיל. ההגדרות שבדף הזה ייכנסו לתוקף רק כשתעברו לבוט החדש.',
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        FormSection(
          title: 'רמת הבוט',
          children: [
            AppSegmentedControl(
              options: [for (final l in BotLevel.values) botLevelLabel(l)],
              selectedIndex: BotLevel.values.indexOf(_level),
              onChanged: enabled
                  ? (i) => setState(() => _level = BotLevel.values[i])
                  : (_) {},
            ),
            Text(
              botLevelDescription(_level),
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
            Text(
              'אפשר לשנות את הרמה לשיחה אחת מתוך השיחה עצמה.',
              style: AppText.bodySmall.copyWith(color: c.textTertiary),
            ),
          ],
        ),
        FormSection(
          title: 'שעות הפעילות',
          children: [
            AppSegmentedControl(
              options: const ['תמיד פעיל', 'בשעות קבועות'],
              selectedIndex: _mode == BotScheduleMode.customHours ? 1 : 0,
              onChanged: enabled
                  ? (i) => setState(
                      () => _mode = i == 1
                          ? BotScheduleMode.customHours
                          : BotScheduleMode.alwaysOn,
                    )
                  : (_) {},
            ),
            if (_mode == BotScheduleMode.alwaysOn)
              Text(
                'הבוט עונה בכל שעה.',
                style: AppText.bodySmall.copyWith(color: c.textSecondary),
              )
            else ...[
              Text(
                'מחוץ לשעות האלה הבוט שותק, וההמתנות שלו (לתשובת הלקוח או לצוות) נספרות רק בתוך השעות.',
                style: AppText.bodySmall.copyWith(color: c.textSecondary),
              ),
              SettingsCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.lg,
                  vertical: Space.sm,
                ),
                child: Column(
                  children: [
                    for (var day = 0; day < 7; day++) ..._dayRows(day, enabled),
                  ],
                ),
              ),
              if (fieldError('hours') != null)
                Text(
                  fieldError('hours')!,
                  style: AppText.bodySmall.copyWith(color: c.textDanger),
                ),
            ],
          ],
        ),
        FormSection(
          title: 'אישור צוות',
          children: [
            SwitchRow(
              title: 'אישור צוות לפני שריון',
              description:
                  'הבוט לא משריין מועד עד שאחד מהצוות מאשר אותו בכרטיס החלטה.',
              value: _approval,
              onChanged: enabled ? (v) => setState(() => _approval = v) : null,
            ),
          ],
        ),
        FormSection(
          title: 'זמנים ותזכורות',
          children: [for (final f in botTimingFields) ..._timing(f, enabled)],
        ),
        FormSection(
          title: 'מקדמה לפי סוג פגישה',
          children: [
            for (final d in botDepositFields)
              AppTextField.currency(
                label: d.label,
                helper: 'השאירו ריק אם אין מקדמה.',
                controller: _deposits[d.key],
                enabled: enabled,
                errorText: fieldError(d.key),
                onAmountChanged: (_) {
                  clearError(d.key);
                  setState(() {});
                },
              ),
          ],
        ),
        FormSection(
          title: 'הטקסטים הקבועים',
          children: [
            Text(
              'ההודעות האלה נשלחות ללקוח כמו שהן, והבוט ממלא בהן את המשתנים שבסוגריים מסולסלים. משתנה שלא מופיע ברשימה של הטקסט לא יוצג ללקוח.',
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
            for (final t in BotTextKey.values) _textField(t, enabled),
          ],
        ),
      ],
    );
  }

  Iterable<Widget> _timing(BotTimingField f, bool enabled) sync* {
    yield _numberField(f, enabled);
    if (f.key == 'holdHours') {
      yield AppTextField(
        label: 'תזכורות לפני שהשריון פג (שעות)',
        helper: 'עד 5 מספרים מופרדים בפסיקים, למשל 24, 6. כל תזכורת יוצאת כשנשארו כך וכך שעות.',
        controller: _reminders,
        enabled: enabled,
        ltr: true,
        errorText: fieldError('holdReminderHours'),
        onChanged: (_) {
          clearError('holdReminderHours');
          setState(() {});
        },
      );
    }
  }

  Widget _textField(BotTextKey t, bool enabled) {
    final c = context.colors;
    final ctrl = _texts[t.key]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        AppTextArea(
          label: t.label,
          helper: t.when,
          controller: ctrl,
          maxLength: 1000,
          minLines: 3,
          maxLines: 8,
          enabled: enabled,
          errorText: fieldError('text.${t.key}'),
          onChanged: (_) {
            clearError('text.${t.key}');
            setState(() {});
          },
        ),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'להוספה בלחיצה:',
              style: AppText.labelSmall.copyWith(color: c.textSecondary),
            ),
            for (final p in t.placeholders)
              Directionality(
                textDirection: TextDirection.ltr,
                child: AppChip(
                  label: '{$p}',
                  onSelected: enabled
                      ? (_) => _insert(ctrl, '{$p}', t.key)
                      : null,
                ),
              ),
          ],
        ),
        Text(
          [
            for (final p in t.placeholders)
              '{$p} ${botPlaceholderMeaning[p] ?? p}',
          ].join(' · '),
          style: AppText.bodySmall.copyWith(color: c.textTertiary),
        ),
      ],
    );
  }

  /// Puts a placeholder where the cursor is (at the end when the field was never focused).
  void _insert(TextEditingController ctrl, String placeholder, String key) {
    final sel = ctrl.selection;
    final at = sel.isValid ? sel.start : ctrl.text.length;
    final end = sel.isValid ? sel.end : ctrl.text.length;
    final text = ctrl.text.replaceRange(at, end, placeholder);
    ctrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at + placeholder.length),
    );
    clearError('text.$key');
    setState(() {});
  }

  // ── hours ──

  List<Widget> _dayRows(int day, bool enabled) {
    final mine = [
      for (var i = 0; i < _windows.length; i++)
        if (_windows[i].day == day) i,
    ]..sort((a, b) => _windows[a].start.compareTo(_windows[b].start));
    final name = botDayName(day);
    if (mine.isEmpty) {
      return [
        DayHoursRow(
          day: name,
          active: false,
          onToggle: enabled
              ? (_) => setState(
                  () => _windows = [
                    ..._windows,
                    BotWindow(day: day, start: '09:00', end: '18:00'),
                  ],
                )
              : (_) {},
          from: const TimeOfDay(hour: 9, minute: 0),
          to: const TimeOfDay(hour: 18, minute: 0),
          onRangeChanged: (_, _) {},
        ),
      ];
    }
    return [
      for (var n = 0; n < mine.length; n++)
        n == 0
            ? DayHoursRow(
                day: name,
                active: true,
                onToggle: enabled
                    ? (_) => setState(
                        () => _windows = [
                          for (final w in _windows)
                            if (w.day != day) w,
                        ],
                      )
                    : (_) {},
                from: parseHm(_windows[mine[n]].start),
                to: parseHm(_windows[mine[n]].end),
                onRangeChanged: (f, t) => _setWindow(mine[n], f, t),
                onAddWindow: enabled ? () => _addWindow(day, mine) : null,
              )
            : Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Row(
                  children: [
                    const SizedBox(width: 56 + Space.sm + 44 + Space.md),
                    AppTimeRangeField(
                      from: parseHm(_windows[mine[n]].start),
                      to: parseHm(_windows[mine[n]].end),
                      enabled: enabled,
                      title: name,
                      onChanged: (f, t) => _setWindow(mine[n], f, t),
                    ),
                    const Spacer(),
                    AppIconButton(
                      icon: AppIcons.trash,
                      semanticLabel: 'הסרת חלון שעות',
                      onPressed: enabled
                          ? () => setState(
                              () => _windows = [
                                for (var i = 0; i < _windows.length; i++)
                                  if (i != mine[n]) _windows[i],
                              ],
                            )
                          : null,
                    ),
                  ],
                ),
              ),
    ];
  }

  void _setWindow(int index, TimeOfDay from, TimeOfDay to) {
    clearError('hours');
    setState(
      () => _windows = [
        for (var i = 0; i < _windows.length; i++)
          i == index
              ? BotWindow(
                  day: _windows[i].day,
                  start: formatTime(from),
                  end: formatTime(to),
                )
              : _windows[i],
      ],
    );
  }

  void _addWindow(int day, List<int> mine) {
    // After the day's last window: two hours later, up to the end of the day.
    final last = _windows[mine.last];
    final lastEnd = parseHm(last.end);
    final start = TimeOfDay(hour: (lastEnd.hour + 1).clamp(0, 22), minute: 0);
    final end = TimeOfDay(hour: (start.hour + 2).clamp(1, 23), minute: 0);
    setState(
      () => _windows = [
        ..._windows,
        BotWindow(day: day, start: formatTime(start), end: formatTime(end)),
      ],
    );
  }
}

bool _sameInts(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

List<BotWindow> _sortedWindows(List<BotWindow> w) => [...w]
  ..sort(
    (a, b) =>
        a.day != b.day ? a.day.compareTo(b.day) : a.start.compareTo(b.start),
  );

bool _sameWindows(List<BotWindow> a, List<BotWindow> b) {
  final x = _sortedWindows(a), y = _sortedWindows(b);
  if (x.length != y.length) return false;
  for (var i = 0; i < x.length; i++) {
    if (x[i] != y[i]) return false;
  }
  return true;
}
