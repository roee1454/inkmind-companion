import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart' show SheetLabel;
import '../data/bot_card_models.dart';
import '../data/bot_cards_repository.dart';
import '../logic/bot_card_format.dart';
import 'bot_card_modals.dart';

const sendEstimate = 'שליחת ההערכה';
const sendSlot = 'שליחת ההצעה';
const sendReject = 'שליחה ללקוח';
const estimateSent = 'ההערכה נשלחה ללקוח';
const slotSent = 'ההצעה נשלחה ללקוח';
const decisionSent = 'ההחלטה נשלחה';

/// What a form of an answer hands to whatever shows it: a sheet with a footer, or the open decision on a computer.
class DecisionFormParts {
  const DecisionFormParts({required this.fields, required this.send, this.busy = false, this.error});

  final Widget fields;

  /// Null while something is missing or the answer is on its way.
  final VoidCallback? send;
  final bool busy;
  final String? error;
}

typedef DecisionFormLayout = Widget Function(BuildContext context, DecisionFormParts form);

/// Sending a form's answer once, and saying what came of it.
mixin CardFormSending<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  bool busy = false;
  String? error;

  Future<void> submit(BotCard card, Future<void> Function(BotCardsRepository repo) action, {required VoidCallback onSent, ValueChanged<String>? onGone}) async {
    setState(() {
      busy = true;
      error = null;
    });
    final err = await decideCard(ref, card, action);
    if (err == null) return onSent();
    if (onGone != null && (!mounted || err.code == cardNotOpen)) return onGone(err.message);
    if (!mounted) return;
    setState(() {
      busy = false;
      error = err.message;
    });
  }
}

/// The price range, the length and the number of sessions of an estimate.
class EstimateForm extends ConsumerStatefulWidget {
  const EstimateForm({super.key, required this.card, required this.layout, required this.onSent, this.onGone, this.columns = false});

  final BotCard card;
  final DecisionFormLayout layout;
  final VoidCallback onSent;

  /// The answer failed and the form is no longer there to say so (the card was decided by somebody else, or another one
  /// was opened meanwhile).
  final ValueChanged<String>? onGone;

  /// The length and the sessions stand side by side, for a wide card.
  final bool columns;

  @override
  ConsumerState<EstimateForm> createState() => _EstimateFormState();
}

class _EstimateFormState extends ConsumerState<EstimateForm> with CardFormSending {
  final _min = TextEditingController();
  final _max = TextEditingController();
  int _minutes = 120;
  int _sessions = 1;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  int? get _lo => AppTextField.parseAmount(_min.text);
  int? get _hi => AppTextField.parseAmount(_max.text);
  bool get _valid => _lo != null && _hi != null && _hi! >= _lo! && _hi! > 0;

  void _send() => submit(
    widget.card,
    (r) => r.estimate(widget.card, priceMin: _lo!, priceMax: _hi!, durationMinutes: _minutes, sessions: _sessions),
    onSent: widget.onSent,
    onGone: widget.onGone,
  );

  @override
  Widget build(BuildContext context) => widget.layout(context, DecisionFormParts(fields: _fields(context), send: _valid && !busy ? _send : null, busy: busy, error: error));

  Widget _fields(BuildContext context) {
    final gap = widget.columns ? Space.lg : Space.sm;
    final length = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetLabel('משך משוער למפגש'),
        AppChoice<int>(
          options: const [('שעה', 60), ('שעתיים', 120), ('3 שעות', 180), ('4 שעות', 240), ('5 שעות', 300), ('6 שעות', 360)],
          value: _minutes,
          onChanged: (v) => setState(() => _minutes = v ?? _minutes),
        ),
      ],
    );
    final sessions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetLabel('מספר מפגשים משוער'),
        AppChoice<int>(
          options: const [('1', 1), ('2', 2), ('3', 3), ('4', 4), ('5', 5)],
          value: _sessions,
          onChanged: (v) => setState(() => _sessions = v ?? _sessions),
        ),
        SizedBox(height: widget.columns ? Space.sm : Space.md),
        Text('הבוט משריין רק את המפגש הראשון.', style: AppText.bodySmall.copyWith(color: context.colors.textSecondary)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetLabel('טווח מחירים'),
        Row(
          crossAxisAlignment: widget.columns ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Expanded(child: AppTextField.currency(hint: 'מינימום', controller: _min, onAmountChanged: (_) => setState(() {}))),
            SizedBox(width: gap),
            Expanded(
              child: AppTextField.currency(
                hint: 'מקסימום',
                controller: _max,
                errorText: _lo != null && _hi != null && _hi! < _lo! ? 'צריך להיות לפחות כמו המינימום' : null,
                onAmountChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.lg),
        if (widget.columns)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: gap,
            children: [Expanded(child: length), Expanded(child: sessions)],
          )
        else ...[length, const SizedBox(height: Space.lg), sessions],
      ],
    );
  }
}

/// Another day and hour, instead of the ones the customer chose.
class ProposeSlotForm extends ConsumerStatefulWidget {
  const ProposeSlotForm({super.key, required this.card, required this.layout, required this.onSent, this.onGone, this.columns = false});

  final BotCard card;
  final DecisionFormLayout layout;
  final VoidCallback onSent;

  /// As in [EstimateForm.onGone].
  final ValueChanged<String>? onGone;

  /// The day and the hour stand side by side, for a wide card.
  final bool columns;

  @override
  ConsumerState<ProposeSlotForm> createState() => _ProposeSlotFormState();
}

class _ProposeSlotFormState extends ConsumerState<ProposeSlotForm> with CardFormSending {
  late DateTime _day;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    final base = widget.card.start?.toLocal();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _day = DateTime((base ?? tomorrow).year, (base ?? tomorrow).month, (base ?? tomorrow).day);
    _time = base == null ? const TimeOfDay(hour: 10, minute: 0) : TimeOfDay(hour: base.hour, minute: base.minute);
  }

  DateTime get _start => DateTime(_day.year, _day.month, _day.day, _time.hour, _time.minute);
  bool get _inPast => !_start.isAfter(DateTime.now());

  Future<void> _pickDay() async {
    final today = DateTime.now();
    final picked = await showAppDatePicker(context, initial: _day.isBefore(today) ? today : _day, firstYear: today.year, lastYear: today.year + 2, title: 'יום');
    if (picked != null && mounted) setState(() => _day = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _pickTime() async {
    final picked = await showAppTimePicker(context, initial: _time, title: 'שעה');
    if (picked != null && mounted) setState(() => _time = picked);
  }

  void _send() => submit(widget.card, (r) => r.proposeSlot(widget.card, _start), onSent: widget.onSent, onGone: widget.onGone);

  @override
  Widget build(BuildContext context) {
    final day = AppSelectField(label: 'יום', value: botDayLabel(_start), onTap: _pickDay);
    final time = AppSelectField(label: 'שעה', value: formatTime(_time), onTap: _pickTime);
    return widget.layout(
      context,
      DecisionFormParts(
        send: !_inPast && !busy ? _send : null,
        busy: busy,
        error: error,
        fields: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.lg,
          children: [
            if (widget.columns)
              Row(
                spacing: Space.lg,
                children: [Expanded(child: day), Expanded(child: time)],
              )
            else ...[day, time],
            if (_inPast) Text('המועד שבחרתם כבר עבר.', style: AppText.bodySmall.copyWith(color: context.colors.textDanger)),
          ],
        ),
      ),
    );
  }
}

/// Why a slot is turned down: one of the fixed reasons, or words for the customer.
class RejectForm extends ConsumerStatefulWidget {
  const RejectForm({super.key, required this.card, required this.layout, required this.onSent, this.onGone});

  final BotCard card;
  final DecisionFormLayout layout;
  final VoidCallback onSent;

  /// As in [EstimateForm.onGone].
  final ValueChanged<String>? onGone;

  @override
  ConsumerState<RejectForm> createState() => _RejectFormState();
}

class _RejectFormState extends ConsumerState<RejectForm> with CardFormSending {
  BotRejectReason _reason = BotRejectReason.artistUnavailable;
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _valid => _reason != BotRejectReason.other || _text.text.trim().isNotEmpty;

  void _send() => submit(
    widget.card,
    (r) => r.reject(widget.card, _reason, text: _reason == BotRejectReason.other ? _text.text : null),
    onSent: widget.onSent,
    onGone: widget.onGone,
  );

  @override
  Widget build(BuildContext context) => widget.layout(context, DecisionFormParts(fields: _fields(context), send: _valid && !busy ? _send : null, busy: busy, error: error));

  Widget _fields(BuildContext context) {
    final c = context.colors;
    void pick(BotRejectReason r) => setState(() => _reason = r);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.md,
      children: [
        Text('הלקוח יקבל את הסיבה ויתבקש לבחור מועד אחר.', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        if (context.onDesk)
          Column(
            children: [
              for (final r in BotRejectReason.values)
                AppPickRow(title: botRejectReasonLabel(r), selected: r == _reason, divider: r != BotRejectReason.values.last, onTap: () => pick(r)),
            ],
          )
        else
          for (final r in BotRejectReason.values)
            Pressable(
              onTap: () => pick(r),
              borderRadius: Radii.md,
              semanticLabel: botRejectReasonLabel(r),
              builder: (_, pressed) => Container(
                padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.md),
                decoration: BoxDecoration(
                  color: pressed ? c.bgSubtle : Colors.transparent,
                  borderRadius: Radii.circular(Radii.md),
                  border: Border.all(color: r == _reason ? c.borderFocus : c.borderDefault, width: r == _reason ? Strokes.thick : Strokes.thin),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(botRejectReasonLabel(r), style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
                    if (r == _reason) AppGlyphIcon(AppIcons.check, color: c.textBrand),
                  ],
                ),
              ),
            ),
        if (_reason == BotRejectReason.other)
          AppTextArea(
            label: 'מה לכתוב ללקוח',
            hint: 'ההודעה נשלחת כמו שהיא כתובה.',
            controller: _text,
            maxLength: 1000,
            minLines: 3,
            maxLines: 6,
            onChanged: (_) => setState(() {}),
          ),
      ],
    );
  }
}
