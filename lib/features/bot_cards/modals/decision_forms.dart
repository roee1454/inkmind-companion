import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/calendar_format.dart' show duration, shekel;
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

  Future<void> submit(BotCard card, Future<void> Function(BotCardsRepository repo) action, {required VoidCallback onSent, ValueChanged<String>? onGone}) =>
      submitWith(() => decideCard(ref, card, action), onSent: onSent, onGone: onGone);

  /// [send] answers with what went wrong, or null.
  Future<void> submitWith(Future<AppError?> Function() send, {required VoidCallback onSent, ValueChanged<String>? onGone}) async {
    setState(() {
      busy = true;
      error = null;
    });
    final err = await send();
    if (err == null) return onSent();
    if (onGone != null && (!mounted || err.code == cardNotOpen)) return onGone(err.message);
    if (!mounted) return;
    setState(() {
      busy = false;
      error = err.message;
    });
  }
}

/// The price range, the length, the number of sessions and the deposit of an estimate. Every job has its own length and
/// deposit, so neither starts chosen: a forgotten choice must not go out as if somebody made it.
class EstimateForm extends ConsumerStatefulWidget {
  const EstimateForm({super.key, required this.onSend, required this.layout, required this.onSent, this.onGone, this.columns = false, this.priceMin, this.priceMax, this.sessions, this.paid = 0});

  /// Sends the terms and answers with what went wrong, or null: from a decision card, or from a project.
  final Future<AppError?> Function(EstimateTerms terms) onSend;
  final DecisionFormLayout layout;
  final VoidCallback onSent;

  /// The answer failed and the form is no longer there to say so (the card was decided by somebody else, or another one
  /// was opened meanwhile).
  final ValueChanged<String>? onGone;

  /// The length and the sessions stand side by side, for a wide card.
  final bool columns;

  /// What the project already says about the price and the sessions, to start from.
  final int? priceMin;
  final int? priceMax;
  final int? sessions;

  /// What the customer already paid towards the piece: the bot asks only for the rest of the deposit.
  final int paid;

  @override
  ConsumerState<EstimateForm> createState() => _EstimateFormState();
}

class _EstimateFormState extends ConsumerState<EstimateForm> with CardFormSending {
  late final _min = TextEditingController(text: widget.priceMin?.toString());
  late final _max = TextEditingController(text: widget.priceMax?.toString());
  final _other = TextEditingController();
  int? _minutes;
  late int _sessions = (widget.sessions ?? 1).clamp(1, 5);

  /// The chosen deposit: an amount, 0 for none, [_otherDeposit] for the amount in [_other]; null until somebody chose.
  int? _depositChoice;

  static const _otherDeposit = -1;
  static const _lengths = [60, 90, 120, 180, 240, 300, 360, 480];
  static const _deposits = [('₪100', 100), ('₪200', 200), ('סכום אחר', _otherDeposit), ('בלי מקדמה', 0)];

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    _other.dispose();
    super.dispose();
  }

  int? get _lo => AppTextField.parseAmount(_min.text);
  int? get _hi => AppTextField.parseAmount(_max.text);
  int? get _deposit => _depositChoice == _otherDeposit ? AppTextField.parseAmount(_other.text) : _depositChoice;

  /// What is wrong with the deposit that was chosen; nothing is said before there is something to say it about.
  String? get _depositError => switch ((_deposit, _hi)) {
    (0, _) when _depositChoice == _otherDeposit => 'בלי מקדמה? אפשר לבחור את זה למעלה',
    (final int d, final int most) when d > most => 'המקדמה גבוהה מהמחיר',
    _ => null,
  };

  bool get _valid =>
      _lo != null && _hi != null && _hi! >= _lo! && _hi! > 0 && _minutes != null && _deposit != null && _depositError == null;

  /// What the bot does about the deposit, with what was already paid.
  String get _depositNote {
    final paid = widget.paid;
    if (paid == 0) return 'הבוט יבקש אותה אחרי שהלקוח בוחר מועד, והיא יורדת מהמחיר הסופי.';
    return switch (_deposit) {
      null => 'הלקוח כבר שילם ${shekel(paid)}, וזה יורד מהמקדמה.',
      0 => 'הלקוח כבר שילם ${shekel(paid)}, וזה יורד מהמחיר הסופי.',
      final d when d > paid => 'הלקוח כבר שילם ${shekel(paid)}, אז הבוט יבקש עוד ${shekel(d - paid)}. הכול יורד מהמחיר הסופי.',
      _ => 'הלקוח כבר שילם ${shekel(paid)}, אז הבוט לא יבקש עוד מקדמה.',
    };
  }

  void _send() => submitWith(
    () => widget.onSend((priceMin: _lo!, priceMax: _hi!, durationMinutes: _minutes!, sessions: _sessions, deposit: _deposit!)),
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
          options: [for (final m in _lengths) (duration(m), m)],
          hint: 'בחרו משך',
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
        Text('הבוט משריין רק את המפגש הראשון.', style: context.under.copyWith(color: context.colors.textSecondary)),
      ],
    );
    final error = _depositError;
    final under = context.under;
    final deposit = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetLabel('מקדמה לעבודה הזאת'),
        // All four in sight from the start, also while none is chosen.
        if (context.onDesk)
          AppSegmentedControl(
            options: [for (final d in _deposits) d.$1],
            selectedIndex: _deposits.indexWhere((d) => d.$2 == _depositChoice),
            onChanged: (i) => setState(() => _depositChoice = _deposits[i].$2),
          )
        else
          AppChoice<int>(options: _deposits, value: _depositChoice, onChanged: (v) => setState(() => _depositChoice = v ?? _depositChoice)),
        if (_depositChoice == _otherDeposit) ...[
          const SizedBox(height: Space.md),
          AppTextField.currency(hint: 'סכום המקדמה', controller: _other, errorText: error, onAmountChanged: (_) => setState(() {})),
        ],
        SizedBox(height: widget.columns ? Space.sm : Space.md),
        if (error != null && _depositChoice != _otherDeposit)
          Text(error, style: under.copyWith(color: context.colors.textDanger))
        else
          Text(_depositNote, style: under.copyWith(color: context.colors.textSecondary)),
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
        const SizedBox(height: Space.lg),
        deposit,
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

  Future<void> _pickTime() async {
    final picked = await showAppTimePicker(context, initial: _time, title: 'שעה');
    if (picked != null && mounted) setState(() => _time = picked);
  }

  void _send() => submit(widget.card, (r) => r.proposeSlot(widget.card, _start), onSent: widget.onSent, onGone: widget.onGone);

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final day = AppDateField(
      label: 'יום',
      value: _day,
      text: (_) => botDayLabel(_start),
      title: 'יום',
      leadingIcon: null,
      opensAt: _day.isBefore(today) ? today : _day,
      firstYear: today.year,
      lastYear: today.year + 2,
      onChanged: (d) => setState(() => _day = d),
    );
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
        Text('הלקוח יקבל את הסיבה ויתבקש לבחור מועד אחר.', style: context.under.copyWith(color: c.textSecondary)),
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
