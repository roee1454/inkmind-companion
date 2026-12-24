import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';
import '../logic/calendar_slots.dart';
import '../state/calendar_state.dart';
import '../widgets/calendar_widgets.dart';
import 'calendar_sheet_frame.dart';
import 'calendar_sheets.dart';

/// The pages of the new-appointment wizard, in order. Price is skipped for kinds that are not billable.
enum _Step {
  who('מי ומה', 'סוג התור והלקוח'),
  schedule('מתי', 'אמן/ית, תאריך ומשך'),
  time('שעה', 'שעה פנויה ביומן'),
  price('מחיר', 'טווח מחיר ומקדמה'),
  review('סיכום', 'בדיקה אחרונה וקביעה');

  const _Step(this.title, this.hint);
  final String title;
  final String hint;
}

/// New appointment as a wizard: one decision per page, a fixed-height sheet, a progress bar on top and
/// back / continue at the bottom. On a computer the dialog is as high as its page, and the bar names the pages. Same server call as before (`calendarDataProvider.create`), same conflict rules.
class NewAppointmentSheet extends ConsumerStatefulWidget {
  const NewAppointmentSheet({super.key, required this.day, this.staffId, this.customer});
  final DateTime day;

  /// Whose appointment it is, when it is booked from their card; they can still be changed.
  final CalCustomer? customer;
  final String? staffId;
  @override
  ConsumerState<NewAppointmentSheet> createState() => _NewState();
}

class _NewState extends ConsumerState<NewAppointmentSheet> {
  static const _durations = [30, 60, 120, 180, 240];
  ApptKind _kind = ApptKind.session;
  CalCustomer? _customer;
  String? _staffId;
  late DateTime _day = widget.day;
  int? _minutes;
  int _length = 120;
  int? _min, _max, _deposit;
  bool _paid = false, _allow = false, _busy = false, _tried = false;
  int _index = 0;
  final _notes = TextEditingController();
  String? _problem;

  @override
  void initState() {
    super.initState();
    _staffId = widget.staffId;
    _customer = widget.customer;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  List<_Step> get _steps => [for (final s in _Step.values) if (s != _Step.price || _kind.billable) s];
  _Step get _step => _steps[_index.clamp(0, _steps.length - 1)];

  /// Whether the page can be left forward. Pages with a required choice show their error after the first try.
  bool _complete(_Step s) => switch (s) {
    _Step.who => _customer != null,
    _Step.time => _minutes != null,
    _ => true,
  };

  void _go(int to) => setState(() {
    _index = to;
    _tried = false;
    _problem = null;
  });

  void _next() {
    if (!_complete(_step)) {
      setState(() => _tried = true);
      return;
    }
    _go(_index + 1);
  }

  Future<void> _submit(String? conflict) async {
    var allow = conflict != null && _allow;
    if (conflict != null && !_allow) {
      final ok = await showAppDialog(context, title: 'המועד תפוס', subtitle: '${shortDate(_day)}, ${minutesToHhmm(_minutes!)}', body: '$conflict אפשר לקבוע בכל זאת כחריגה, או לבחור שעה אחרת.', confirmLabel: 'קביעה כחריגה', cancelLabel: 'בחירת שעה אחרת', destructive: true);
      if (ok != true) {
        if (mounted) _go(_steps.indexOf(_Step.time));
        return;
      }
      allow = true;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final start = DateTime(_day.year, _day.month, _day.day, _minutes! ~/ 60, _minutes! % 60);
      final created = await ref.read(calendarDataProvider.notifier).create(
        customerId: _customer!.id,
        staffId: _staffId!,
        start: start,
        minutes: _length,
        kind: _kind,
        priceMin: _kind.billable ? _min : null,
        priceMax: _kind.billable ? (_max ?? _min) : null,
        deposit: _kind.billable ? _deposit : null,
        depositPaid: _paid,
        notes: _notes.text,
        allowException: allow,
      );
      if (mounted) {
        ref.read(calendarFocusProvider.notifier).pick(created.day);
        AppToast.show(context, 'התור נקבע: ${created.clientName}, ${shortDate(created.day)} ${created.startText}', done: true);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) setState(() => _problem = e is AppError ? e.message : AppError.unexpected.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(calendarDataProvider).value;
    final staff = data?.staff ?? const <CalStaff>[];
    _staffId ??= staff.isEmpty ? null : staff.first.id;
    final artist = data?.staffById(_staffId);
    final conflict = data == null || _minutes == null || _staffId == null ? null : conflictReason(data, _day, _staffId!, _minutes!, _length);
    final last = _index == _steps.length - 1;
    // With the keyboard open the sheet has little room left: keep only the progress and the page name on top and the
    // main button at the bottom, so the field being typed in stays visible.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final desk = context.onDesk;

    return CalSheetFrame(
      title: 'תור חדש',
      fixedHeight: !desk,
      scrollKey: ValueKey(_step),
      header: _WizardHeader(steps: [for (final s in _steps) s.title], index: _index, hint: _step.hint, context: _context(artist), compact: typing),
      body: ConstrainedBox(
        // The pages differ in height; the short ones share one, so the buttons stay in place under the mouse.
        constraints: BoxConstraints(minHeight: desk ? 320 : 0),
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
          layoutBuilder: (current, previous) => Stack(alignment: desk ? Alignment.topCenter : Alignment.center, children: [...previous, ?current]),
          child: KeyedSubtree(key: ValueKey(_step), child: _page(context, _step, staff, artist, conflict)),
        ),
      ),
      footer: SheetActions(
        primaryLabel: last ? 'קביעת תור' : 'המשך',
        onPrimary: _busy ? null : (last ? () => _submit(conflict) : _next),
        secondaryLabel: _index == 0 ? 'ביטול' : 'חזרה',
        onSecondary: () => _index == 0 ? Navigator.pop(context) : _go(_index - 1),
      ),
    );
  }

  /// What was chosen on earlier pages, kept in sight so nothing has to be remembered from one page to the next.
  String? _context(CalStaff? artist) => switch (_step) {
    _Step.who || _Step.price || _Step.review => null,
    _Step.schedule => _customer?.name,
    _Step.time => [?artist?.name, shortDate(_day), duration(_length)].join(' · '),
  };

  Widget _page(BuildContext context, _Step step, List<CalStaff> staff, CalStaff? artist, String? conflict) {
    final c = context.colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: switch (step) {
      _Step.who => [
        AppSegmentedControl(
          options: [for (final k in ApptKind.values) k.label],
          selectedIndex: _kind.index,
          onChanged: (i) => setState(() {
            _kind = ApptKind.values[i];
            _length = _kind == ApptKind.session ? 120 : 30;
            _minutes = null;
          }),
        ),
        const SizedBox(height: Space.lg),
        AppSelectField(
          label: 'לקוח',
          value: _customer?.name,
          hint: 'בחירת לקוח',
          leadingIcon: AppIcons.user,
          errorText: _tried && _customer == null ? 'צריך לבחור לקוח כדי להמשיך' : null,
          onTap: () async {
            final picked = await showCalSheet<CalCustomer>(context, const CalCustomerPicker());
            if (picked != null && mounted) setState(() => _customer = picked);
          },
        ),
      ],
      _Step.schedule => [
        AppSelectField(
          label: 'אמן/ית',
          value: artist?.name,
          onTap: staff.isEmpty
              ? null
              : () async {
                  final id = await showAppOptionsSheet<String>(context, title: 'אמן/ית', options: [for (final s in staff) AppOption(s.id, s.name)], selected: _staffId);
                  if (id != null && mounted) {
                    setState(() {
                      _staffId = id;
                      _minutes = null;
                    });
                  }
                },
        ),
        const SizedBox(height: Space.md),
        AppSelectField(
          label: 'תאריך',
          value: longDate(_day),
          leadingIcon: AppIcons.calendar,
          onTap: () async {
            final d = await showAppDatePicker(context, initial: _day);
            if (d != null && mounted) {
              setState(() {
                _day = dateOnly(d);
                _minutes = null;
              });
            }
          },
        ),
        const SizedBox(height: Space.lg),
        const CalFieldLabel('משך'),
        AppChoice<int>(
          options: [for (final m in _durations) (duration(m), m)],
          value: _length,
          onChanged: (m) => setState(() {
            _length = m ?? _length;
            _minutes = null;
          }),
        ),
      ],
      _Step.time => [
        SlotPicker(day: _day, staffId: _staffId, minutes: _length, selected: _minutes, onChanged: (m) => setState(() => _minutes = m)),
        if (_tried && _minutes == null) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text('צריך לבחור שעה כדי להמשיך', style: AppText.caption.copyWith(color: c.textDanger))),
        ConflictNotice(reason: conflict, allow: _allow, onAllow: (v) => setState(() => _allow = v)),
      ],
      _Step.price => [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: AppAmountField(label: 'מחיר מ-', value: _min, onChanged: (v) => _min = v)),
          const SizedBox(width: Space.md),
          Expanded(child: AppAmountField(label: 'עד', value: _max, onChanged: (v) => _max = v)),
        ]),
        const SizedBox(height: Space.md),
        AppAmountField(label: 'מקדמה', value: _deposit, onChanged: (v) => setState(() => _deposit = v)),
        const SizedBox(height: Space.md),
        CalSwitchRow(title: 'המקדמה התקבלה', subtitle: 'תירשם בספר התשלומים', value: _paid, onChanged: (_deposit ?? 0) > 0 ? (v) => setState(() => _paid = v) : null),
      ],
      _Step.review => [
        _Summary(rows: [
          ('סוג', _kind.label),
          ('לקוח', _customer?.name ?? ''),
          ('אמן/ית', artist?.name ?? ''),
          ('מתי', '${shortDate(_day)}, ${minutesToHhmm(_minutes!)} · ${duration(_length)}'),
          if (_kind.billable && _min != null) ('מחיר', (_max != null && _max != _min) ? '${shekel(_min!)} ${context.onDesk ? 'עד' : '–'} ${shekel(_max!)}' : shekel(_min!)),
          if (_kind.billable && (_deposit ?? 0) > 0) ('מקדמה', '${shekel(_deposit!)}${_paid ? ' · התקבלה' : ''}'),
        ], conflict: conflict != null && _allow),
        const SizedBox(height: Space.lg),
        AppTextArea(label: 'הערות', hint: 'מה חשוב לדעת על התור?', controller: _notes, maxLength: 500),
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ],
    });
  }
}

/// Title, a segment per page (done and current filled) and the name of the current page.
class _WizardHeader extends StatelessWidget {
  const _WizardHeader({required this.steps, required this.index, required this.hint, this.context, this.compact = false});
  final List<String> steps;
  final int index;
  final String hint;

  /// Earlier choices shown under the hint.
  final String? context;

  /// Only the progress bar and the page name.
  final bool compact;

  @override
  Widget build(BuildContext buildContext) {
    final c = buildContext.colors;
    if (buildContext.onDesk) return _desk(c);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!compact) ...[
        Text('תור חדש', style: AppText.labelMedium.copyWith(color: c.textTertiary)),
        const SizedBox(height: Space.sm),
      ],
      Semantics(label: 'שלב ${index + 1} מתוך ${steps.length}', excludeSemantics: true, child: Row(children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(width: Space.xs),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 4,
              decoration: BoxDecoration(color: i <= index ? c.actionPrimary : c.borderDefault, borderRadius: BorderRadius.circular(Radii.full)),
            ),
          ),
        ],
      ])),
      SizedBox(height: compact ? Space.sm : Space.md),
      Semantics(
        header: true,
        child: Text(steps[index], style: AppText.titleSmall.copyWith(color: c.textPrimary)),
      ),
      if (!compact) Text(hint, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
      if (!compact && context != null) Padding(padding: const EdgeInsets.only(top: Space.xs), child: Text(context!, style: AppText.labelSmall.copyWith(color: c.textBrand))),
    ]);
  }

  Widget _desk(AppColors c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    SheetHeader(title: 'תור חדש', subtitle: hint),
    const SizedBox(height: Space.lg),
    Semantics(
      label: 'שלב ${index + 1} מתוך ${steps.length}: ${steps[index]}',
      excludeSemantics: true,
      child: Row(spacing: Space.xs, children: [
        for (final (i, name) in steps.indexed)
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 3,
                decoration: BoxDecoration(color: i <= index ? c.actionPrimary : c.borderDefault, borderRadius: BorderRadius.circular(Radii.full)),
              ),
              const SizedBox(height: 6),
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: (i == index ? AppText.labelSmall : AppText.caption).copyWith(color: i == index ? c.textBrand : c.textSecondary)),
            ]),
          ),
      ]),
    ),
    if (context != null) ...[const SizedBox(height: Space.md), Text(context!, style: AppText.labelMedium.copyWith(color: c.textLink))],
  ]);
}

/// The choices, one per line, label then value. Calm: no card per row.
class _Summary extends StatelessWidget {
  const _Summary({required this.rows, required this.conflict});
  final List<(String, String)> rows;
  final bool conflict;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onDesk) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CalKeyValueCard(tile: true, rows: [for (final r in rows) KeyValueRow(label: r.$1, value: r.$2)]),
        if (conflict) ...[
          const SizedBox(height: Space.sm),
          Text('התור יסומן כחריגה ביומן', style: AppText.caption.copyWith(color: c.textWarning)),
        ],
      ]);
    }
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(Radii.lg)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: Space.md),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 72, child: Text(rows[i].$1, style: AppText.bodySmall.copyWith(color: c.textSecondary))),
            Expanded(child: Text(rows[i].$2, style: AppText.labelLarge.copyWith(color: c.textPrimary))),
          ]),
        ],
        if (conflict) ...[
          const SizedBox(height: Space.md),
          Text('התור יסומן כחריגה ביומן', style: AppText.caption.copyWith(color: c.textWarning)),
        ],
      ]),
    );
  }
}
