import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/modals/sheet_frame.dart';
import '../data/bot_card_models.dart';
import '../data/bot_cards_repository.dart';
import '../logic/bot_card_format.dart';
import '../state/bot_cards_state.dart';
import '../widgets/card_references.dart';

/// Says what happened. The card that was decided leaves the list and takes its own context with it, so the message is
/// shown by the page, which stays.
typedef BotCardNotify = void Function(String message, FeedbackTone tone);

/// Sends one decision and takes the card off the list. Returns the error text, or null when it went through. When the
/// card was decided by somebody else first (409) the list reloads, so it disappears on its own.
Future<String?> decideCard(WidgetRef ref, BotCard card, Future<void> Function(BotCardsRepository repo) action) async {
  try {
    await action(ref.read(botCardsRepositoryProvider));
    ref.read(botCardsProvider.notifier).drop(card);
    ref.read(botCardsProvider.notifier).refresh();
    return null;
  } on AppError catch (e) {
    if (e.code == 'bot_card_not_open') ref.read(botCardsProvider.notifier).refresh();
    return e.message;
  }
}

/// What the customer is told, for the confirmation before an action that speaks to them.
String? _confirmBody(BotCardAction a, BotCardKind k) => switch (a) {
  BotCardAction.decline => 'הלקוח יקבל הודעה שהעבודה לא מתאימה לסטודיו.',
  BotCardAction.needsConsultation => 'הלקוח יוזמן לפגישת ייעוץ לפני שמעריכים את העבודה.',
  BotCardAction.approve when k == BotCardKind.approval => 'המועד ישוריין והלקוח יקבל הודעה עם מה שנשאר להשלים.',
  BotCardAction.approve => 'ההצהרה תאושר והבוט ימשיך עם הלקוח.',
  BotCardAction.verify => 'התשלום יאושר והלקוח יקבל הודעה שהתור נקבע.',
  BotCardAction.unrelated => 'הבוט יבקש מהלקוח אישור תשלום מתאים.',
  BotCardAction.willTalk => 'הבוט יפסיק לטפל בהצהרה, ואתם תדברו עם הלקוח.',
  BotCardAction.reject => 'הלקוח יקבל הודעה שהתשלום או ההצהרה לא התקבלו, ויתבקש לשלוח שוב.',
  BotCardAction.refund => 'המקדמה תסומן להחזרה ללקוח.',
  BotCardAction.forfeit => 'המקדמה תישאר בסטודיו ולא תוחזר.',
  BotCardAction.credit => 'המקדמה תישמר כזיכוי לתור הבא של הלקוח.',
  _ => null,
};

/// Runs an action that needs no form: asks first (the customer hears about it), then sends it.
Future<void> runSimpleAction(BuildContext context, WidgetRef ref, BotCard card, BotCardAction action, BotCardNotify notify) async {
  final body = _confirmBody(action, card.kind);
  if (body != null) {
    final ok = await showAppDialog(
      context,
      title: botCardActionLabel(action, card.kind),
      subtitle: card.customerName,
      body: body,
      confirmLabel: 'אישור',
      cancelLabel: 'ביטול',
      destructive: action == BotCardAction.decline || action == BotCardAction.reject || action == BotCardAction.forfeit,
    );
    if (ok != true || !context.mounted) return;
  }
  final err = await decideCard(ref, card, (r) => r.simple(card, action));
  notify(err ?? 'ההחלטה נשלחה', err == null ? FeedbackTone.success : FeedbackTone.danger);
}

// ───────────── estimate ─────────────

Future<bool?> showEstimateSheet(BuildContext context, {required BotCard card, required BotCardNotify notify}) =>
    showSheet<bool>(context, (_) => EstimateSheet(card: card, notify: notify));

class EstimateSheet extends ConsumerStatefulWidget {
  const EstimateSheet({super.key, required this.card, required this.notify});

  final BotCard card;
  final BotCardNotify notify;

  @override
  ConsumerState<EstimateSheet> createState() => _EstimateSheetState();
}

class _EstimateSheetState extends ConsumerState<EstimateSheet> {
  final _min = TextEditingController();
  final _max = TextEditingController();
  int _minutes = 120;
  int _sessions = 1;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  int? get _lo => AppTextField.parseAmount(_min.text);
  int? get _hi => AppTextField.parseAmount(_max.text);
  bool get _valid => _lo != null && _hi != null && _hi! >= _lo! && _hi! > 0;

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await decideCard(
      ref,
      widget.card,
      (r) => r.estimate(widget.card, priceMin: _lo!, priceMax: _hi!, durationMinutes: _minutes, sessions: _sessions),
    );
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pop(true);
      widget.notify('ההערכה נשלחה ללקוח', FeedbackTone.success);
      return;
    }
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = widget.card.details;
    return SheetFrame(
      title: 'הערכת מחיר${widget.card.customerName == null ? '' : ' · ${widget.card.customerName}'}',
      footer: SheetActions(
        primaryLabel: 'שליחת ההערכה',
        onPrimary: _valid && !_busy ? _send : null,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(false),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[AppBanner(message: _error!, tone: FeedbackTone.danger), const SizedBox(height: Space.lg)],
          if (d?.description != null) ...[
            Text(d!.description!, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: Space.lg),
          ],
          if (widget.card.referenceImages.isNotEmpty) ...[
            CardReferences(card: widget.card),
            const SizedBox(height: Space.lg),
          ],
          const SheetLabel('טווח מחירים'),
          Row(
            children: [
              Expanded(child: AppTextField.currency(hint: 'מינימום', controller: _min, onAmountChanged: (_) => setState(() {}))),
              const SizedBox(width: Space.sm),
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
          const SheetLabel('משך משוער למפגש'),
          AppChoice<int>(
            options: const [('שעה', 60), ('שעתיים', 120), ('3 שעות', 180), ('4 שעות', 240), ('5 שעות', 300), ('6 שעות', 360)],
            value: _minutes,
            onChanged: (v) => setState(() => _minutes = v ?? _minutes),
          ),
          const SizedBox(height: Space.lg),
          const SheetLabel('מספר מפגשים משוער'),
          AppChoice<int>(
            options: const [('1', 1), ('2', 2), ('3', 3), ('4', 4), ('5', 5)],
            value: _sessions,
            onChanged: (v) => setState(() => _sessions = v ?? _sessions),
          ),
          const SizedBox(height: Space.md),
          Text('הבוט משריין רק את המפגש הראשון.', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

// ───────────── propose another slot ─────────────

Future<bool?> showProposeSlotSheet(BuildContext context, {required BotCard card, required BotCardNotify notify}) =>
    showSheet<bool>(context, (_) => ProposeSlotSheet(card: card, notify: notify));

class ProposeSlotSheet extends ConsumerStatefulWidget {
  const ProposeSlotSheet({super.key, required this.card, required this.notify});

  final BotCard card;
  final BotCardNotify notify;

  @override
  ConsumerState<ProposeSlotSheet> createState() => _ProposeSlotSheetState();
}

class _ProposeSlotSheetState extends ConsumerState<ProposeSlotSheet> {
  late DateTime _day;
  late TimeOfDay _time;
  bool _busy = false;
  String? _error;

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
    if (picked != null) setState(() => _day = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _pickTime() async {
    final picked = await showAppTimePicker(context, initial: _time, title: 'שעה');
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await decideCard(ref, widget.card, (r) => r.proposeSlot(widget.card, _start));
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pop(true);
      widget.notify('ההצעה נשלחה ללקוח', FeedbackTone.success);
      return;
    }
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SheetFrame(
      title: 'הצעת מועד אחר${widget.card.customerName == null ? '' : ' · ${widget.card.customerName}'}',
      footer: SheetActions(
        primaryLabel: 'שליחת ההצעה',
        onPrimary: !_inPast && !_busy ? _send : null,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(false),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (_error != null) AppBanner(message: _error!, tone: FeedbackTone.danger),
          if (widget.card.start != null) Text('המועד שהלקוח ביקש: ${botSlotLabel(widget.card.start!)}', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          AppSelectField(label: 'יום', value: botDayLabel(_start), onTap: _pickDay),
          AppSelectField(label: 'שעה', value: formatTime(_time), onTap: _pickTime),
          if (_inPast) Text('המועד שבחרתם כבר עבר.', style: AppText.bodySmall.copyWith(color: c.textDanger)),
        ],
      ),
    );
  }
}

// ───────────── reject a slot ─────────────

Future<bool?> showRejectSheet(BuildContext context, {required BotCard card, required BotCardNotify notify}) =>
    showSheet<bool>(context, (_) => RejectSheet(card: card, notify: notify));

class RejectSheet extends ConsumerStatefulWidget {
  const RejectSheet({super.key, required this.card, required this.notify});

  final BotCard card;
  final BotCardNotify notify;

  @override
  ConsumerState<RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends ConsumerState<RejectSheet> {
  BotRejectReason _reason = BotRejectReason.artistUnavailable;
  final _text = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _valid => _reason != BotRejectReason.other || _text.text.trim().isNotEmpty;

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await decideCard(ref, widget.card, (r) => r.reject(widget.card, _reason, text: _reason == BotRejectReason.other ? _text.text : null));
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pop(true);
      widget.notify('ההחלטה נשלחה', FeedbackTone.success);
      return;
    }
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SheetFrame(
      title: 'לדחות את המועד${widget.card.customerName == null ? '' : ' · ${widget.card.customerName}'}',
      footer: SheetActions(
        primaryLabel: 'שליחה ללקוח',
        onPrimary: _valid && !_busy ? _send : null,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(false),
        destructive: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          if (_error != null) AppBanner(message: _error!, tone: FeedbackTone.danger),
          Text('הלקוח יקבל את הסיבה ויתבקש לבחור מועד אחר.', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          for (final r in BotRejectReason.values)
            Pressable(
              onTap: () => setState(() => _reason = r),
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
      ),
    );
  }
}
