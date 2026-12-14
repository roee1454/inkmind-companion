import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/platform/url_opener.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../../settings/data/customer_bot_models.dart' show BotLevel;
import '../data/chats_repository.dart';
import '../state/bot_draft_state.dart';
import '../logic/chat_format.dart';
import '../logic/thread_view.dart';
import '../state/chats_state.dart';
import '../state/thread_state.dart';
import 'sheet_frame.dart';

// The conversation modals. Sheets: price quote, receipt, resume bot, template, new conversation, gallery, overflow,
// health declaration. Dialogs: cancel appointment, deposit without receipt, slot conflict.

ThreadController _thread(WidgetRef ref, String chatId) =>
    ref.read(threadProvider(chatId).notifier);

void _done(BuildContext context, String message) {
  Navigator.of(context).pop(true);
  AppToast.show(context, message);
}

// ───────────── 1. price quote / sketch approval ─────────────

Future<bool?> showPriceQuoteSheet(
  BuildContext context, {
  required String chatId,
  required AppointmentBrief appointment,
  required bool sketch,
}) => showSheet<bool>(
  context,
  (_) =>
      PriceQuoteSheet(chatId: chatId, appointment: appointment, sketch: sketch),
);

class PriceQuoteSheet extends ConsumerStatefulWidget {
  const PriceQuoteSheet({
    super.key,
    required this.chatId,
    required this.appointment,
    required this.sketch,
  });
  final String chatId;
  final AppointmentBrief appointment;
  final bool sketch;
  @override
  ConsumerState<PriceQuoteSheet> createState() => _PriceQuoteSheetState();
}

class _PriceQuoteSheetState extends ConsumerState<PriceQuoteSheet> {
  late int _minutes = widget.sketch ? 60 : 120;
  int _sessions = 1;
  int _deposit = 200;
  late final _min = TextEditingController(
    text: _fmt(widget.appointment.priceMin),
  );
  late final _max = TextEditingController(
    text: _fmt(widget.appointment.priceMax),
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  static String _fmt(int? v) => v == null
      ? ''
      : const ThousandsSeparatorFormatter()
            .formatEditUpdate(
              TextEditingValue.empty,
              TextEditingValue(text: '$v'),
            )
            .text;

  bool get _valid {
    if (widget.sketch) return true;
    final lo = AppTextField.parseAmount(_min.text),
        hi = AppTextField.parseAmount(_max.text);
    return lo != null && hi != null && lo > 0 && hi >= lo;
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final lo = widget.sketch ? 0 : AppTextField.parseAmount(_min.text)!;
    final hi = widget.sketch ? 0 : AppTextField.parseAmount(_max.text)!;
    final err = await _thread(ref, widget.chatId).run(
      (r) => r.sendPriceQuote(
        widget.appointment.id,
        min: lo,
        max: hi,
        deposit: _deposit,
        durationMinutes: _minutes,
        sessions: widget.sketch ? null : _sessions,
      ),
    );
    if (!mounted) return;
    if (err == null)
      return _done(
        context,
        widget.sketch ? 'האישור נשלח ללקוח' : 'ההצעה נשלחה ללקוח',
      );
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final durations = widget.sketch
        ? const [('30 דק׳', 30), ('45 דק׳', 45), ('שעה', 60), ('1.5 שעות', 90)]
        : const [
            ('שעה', 60),
            ('2 שעות', 120),
            ('3 שעות', 180),
            ('4 שעות', 240),
            ('5 שעות', 300),
          ];
    final deposits = widget.sketch
        ? const [('ללא', 0), ('₪100', 100), ('₪150', 150), ('₪200', 200)]
        : const [('₪200', 200), ('₪350', 350), ('₪500', 500), ('ללא', 0)];
    return SheetFrame(
      title: widget.sketch ? 'אישור פגישת סקיצה' : 'הצעת מחיר',
      footer: SheetActions(
        primaryLabel: widget.sketch ? 'שליחת אישור' : 'שליחת ההצעה',
        onPrimary: _valid && !_busy ? _send : null,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(false),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) ...[
            AppBanner(message: _error!, tone: FeedbackTone.danger),
            const SizedBox(height: Space.lg),
          ],
          SheetLabel(widget.sketch ? 'משך פגישת הסקיצה' : 'משך עבודה משוער'),
          ChoiceChips<int>(
            options: durations,
            value: _minutes,
            onChanged: (v) => setState(() => _minutes = v),
          ),
          const SizedBox(height: Space.lg),
          if (!widget.sketch) ...[
            const SheetLabel('מספר מפגשים משוער'),
            ChoiceChips<int>(
              options: const [('1', 1), ('2', 2), ('3', 3), ('4+', 4)],
              value: _sessions,
              onChanged: (v) => setState(() => _sessions = v),
            ),
            const SizedBox(height: Space.lg),
            const SheetLabel('טווח מחירים משוער למפגש'),
            Row(
              children: [
                Expanded(
                  child: AppTextField.currency(
                    hint: 'מינימום',
                    controller: _min,
                    onAmountChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: AppTextField.currency(
                    hint: 'מקסימום',
                    controller: _max,
                    onAmountChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.lg),
          ] else ...[
            Text(
              'בפגישת סקיצה לא שולחים מחיר. מקדמה, אם נגבית, משריינת את המועד ומקוזזת מהקעקוע.',
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: Space.lg),
          ],
          SheetLabel(widget.sketch ? 'מקדמה לשריון הפגישה' : 'סכום מקדמה'),
          ChoiceChips<int>(
            options: deposits,
            value: _deposit,
            onChanged: (v) => setState(() => _deposit = v),
          ),
        ],
      ),
    );
  }
}

// ───────────── 2. receipt verification ─────────────

Future<bool?> showReceiptSheet(
  BuildContext context, {
  required String chatId,
  required AppointmentBrief appointment,
}) => showSheet<bool>(
  context,
  (_) => ReceiptVerificationSheet(chatId: chatId, appointment: appointment),
);

class ReceiptVerificationSheet extends ConsumerStatefulWidget {
  const ReceiptVerificationSheet({
    super.key,
    required this.chatId,
    required this.appointment,
  });
  final String chatId;
  final AppointmentBrief appointment;
  @override
  ConsumerState<ReceiptVerificationSheet> createState() => _ReceiptState();
}

class _ReceiptState extends ConsumerState<ReceiptVerificationSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _run(
    Future<void> Function(ChatsRepository) action,
    String ok,
  ) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await _thread(ref, widget.chatId).run(action);
    if (!mounted) return;
    if (err == null) return _done(context, ok);
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final a = widget.appointment;
    return SheetFrame(
      title: 'אימות אסמכתה',
      footer: SheetActions(
        primaryLabel: 'אישור התשלום',
        onPrimary: _busy
            ? null
            : () =>
                  _run((r) => r.confirmDeposit(widget.chatId), 'המקדמה אושרה'),
        secondaryLabel: 'לבקש צילום ברור',
        onSecondary: _busy
            ? null
            : () => _run(
                (r) => r.rejectReceipt(widget.chatId),
                'נשלחה ללקוח בקשה לצילום ברור',
              ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) ...[
            AppBanner(message: _error!, tone: FeedbackTone.danger),
            const SizedBox(height: Space.lg),
          ],
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: c.bgSubtle,
              borderRadius: Radii.circular(Radii.md),
              border: Border.all(color: c.borderDefault),
            ),
            clipBehavior: Clip.antiAlias,
            child: a.hasReceipt && a.receiptUrl!.startsWith('http')
                ? Image.network(
                    a.receiptUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      AppIcons.fileText,
                      size: 72,
                      color: c.iconSecondary,
                    ),
                  )
                : a.hasReceipt
                ? Icon(AppIcons.fileText, size: 72, color: c.iconSecondary)
                : Center(
                    child: Text(
                      'לא נמצאה תמונת אסמכתה בשיחה.',
                      style: AppText.bodySmall.copyWith(color: c.textSecondary),
                    ),
                  ),
          ),
          const SizedBox(height: Space.lg),
          KeyValueRow(
            label: 'מקדמה נדרשת',
            value: a.deposit == null ? '—' : '₪${a.deposit}',
          ),
          if (!a.hasReceipt) ...[
            const SizedBox(height: Space.md),
            const AppBanner(
              message: 'אפשר לאשר גם בלי אסמכתה, אחרי אימות ידני.',
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────── 3. resume the bot ─────────────

Future<bool?> showResumeBotSheet(
  BuildContext context, {
  required ChatSummary chat,
}) => showSheet<bool>(context, (_) => ResumeBotSheet(chat: chat));

class ResumeBotSheet extends ConsumerStatefulWidget {
  const ResumeBotSheet({super.key, required this.chat});
  final ChatSummary chat;
  @override
  ConsumerState<ResumeBotSheet> createState() => _ResumeState();
}

class _ResumeState extends ConsumerState<ResumeBotSheet> {
  final _note = TextEditingController();
  bool _now = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _go(bool windowOpen) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await _thread(
      ref,
      widget.chat.id,
    ).resume(instruction: _note.text, answerNow: windowOpen && _now);
    if (!mounted) return;
    if (err == null) return _done(context, 'השיחה חזרה לבוט');
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final windowOpen = widget.chat.windowOpen(DateTime.now());
    final reason = widget.chat.staffCallReason;
    return SheetFrame(
      title: 'החזרת השיחה לבוט',
      footer: SheetActions(
        primaryLabel: windowOpen && _now ? 'החזרה ומענה עכשיו' : 'החזרה לבוט',
        onPrimary: _busy ? null : () => _go(windowOpen),
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(false),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) ...[
            AppBanner(message: _error!, tone: FeedbackTone.danger),
            const SizedBox(height: Space.lg),
          ],
          if (reason != null) ...[
            AppBanner(
              message: 'השיחה עברה לצוות כי: ${staffReasonLabel(reason)}',
            ),
            const SizedBox(height: Space.lg),
          ],
          AppTextArea(
            label: 'הנחיה לבוט (לא חובה)',
            hint: 'למשל: אישרתי את הסקיצה, המחיר 600 ₪, להציע תור לשלישי או חמישי.',
            helper: 'הלקוח לא רואה את ההנחיה. הבוט משתמש בה כדי לנסח את התשובה ולקבוע תורים.',
            controller: _note,
          ),
          const SizedBox(height: Space.lg),
          if (!windowOpen)
            Text(
              'חלון 24 השעות של וואטסאפ נסגר, אז הבוט לא יכול לכתוב ראשון. הוא יענה כשהלקוח יכתוב.',
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            )
          else
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'שהבוט יענה עכשיו',
                        style: AppText.labelLarge.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        'אחרת הוא ימתין להודעה הבאה של הלקוח.',
                        style: AppText.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSwitch(
                  value: _now,
                  onChanged: (v) => setState(() => _now = v),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ───────────── 4. send an approved template ─────────────

Future<bool?> showSendTemplateSheet(
  BuildContext context, {
  required String chatId,
  required String customerName,
}) => showSheet<bool>(
  context,
  (_) => SendTemplateSheet(chatId: chatId, customerName: customerName),
);

class SendTemplateSheet extends ConsumerStatefulWidget {
  const SendTemplateSheet({
    super.key,
    required this.chatId,
    required this.customerName,
  });
  final String chatId;
  final String customerName;
  @override
  ConsumerState<SendTemplateSheet> createState() => _SendTemplateState();
}

class _SendTemplateState extends ConsumerState<SendTemplateSheet> {
  late final Future<List<MessageTemplate>> _templates = ref
      .read(chatsRepositoryProvider)
      .templates();
  MessageTemplate? _picked;
  List<TextEditingController> _params = [];
  bool _busy = false;
  String? _error;

  void _pick(MessageTemplate t) => setState(() {
    for (final p in _params) {
      p.dispose();
    }
    _picked = t;
    _params = [
      for (var i = 0; i < t.params.length; i++)
        TextEditingController(
          text: i == 0 ? widget.customerName.split(' ').first : '',
        ),
    ];
  });

  @override
  void dispose() {
    for (final p in _params) {
      p.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await _thread(
      ref,
      widget.chatId,
    ).sendTemplate(_picked!, [for (final p in _params) p.text.trim()]);
    if (!mounted) return;
    if (err == null) return _done(context, 'התבנית נשלחה');
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = _picked;
    final values = [for (final p in _params) p.text.trim()];
    return SheetFrame(
      title: 'שליחת תבנית מאושרת',
      footer: SheetActions(
        primaryLabel: 'שליחה',
        onPrimary: t == null || _busy || values.any((v) => v.isEmpty)
            ? null
            : _send,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(false),
      ),
      body: FutureBuilder<List<MessageTemplate>>(
        future: _templates,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done)
            return const Padding(
              padding: EdgeInsets.all(Space.xl),
              child: Center(child: AppSpinner()),
            );
          if (snap.hasError)
            return AppBanner(
              message: 'לא הצלחנו לטעון את התבניות.',
              tone: FeedbackTone.danger,
            );
          final list = snap.data!;
          if (list.isEmpty)
            return const AppBanner(
              message: 'אין תבניות מאושרות. אפשר לאשר תבניות בהגדרות הוואטסאפ.',
              tone: FeedbackTone.warning,
            );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) ...[
                AppBanner(message: _error!, tone: FeedbackTone.danger),
                const SizedBox(height: Space.lg),
              ],
              const SheetLabel('תבנית'),
              for (final x in list)
                _OptionTile(
                  title: x.displayName,
                  subtitle: x.name,
                  selected: t?.name == x.name,
                  onTap: () => _pick(x),
                ),
              if (t != null) ...[
                const SizedBox(height: Space.md),
                for (var i = 0; i < t.params.length; i++) ...[
                  AppTextField(
                    label: '${t.params[i]} (משתנה ${i + 1})',
                    controller: _params[i],
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: Space.md),
                ],
                const SheetLabel('תצוגה מקדימה'),
                Container(
                  padding: const EdgeInsets.all(Space.md),
                  decoration: BoxDecoration(
                    color: c.bgAccentSubtle,
                    borderRadius: Radii.circular(Radii.md),
                  ),
                  child: Text(
                    t.render(values),
                    style: AppText.bodyMedium.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.leading,
  });
  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.md,
        semanticLabel: title,
        builder: (_, _) => Container(
          padding: const EdgeInsets.all(Space.md),
          decoration: BoxDecoration(
            color: selected ? c.bgAccentSubtle : c.bgSurface,
            borderRadius: Radii.circular(Radii.md),
            border: Border.all(
              color: selected ? c.borderFocus : c.borderDefault,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: Space.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.labelLarge.copyWith(color: c.textPrimary),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        subtitle,
                        style: AppText.caption.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) Icon(AppIcons.check, color: c.textBrand),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────── 5. new conversation ─────────────

/// Opens the new-conversation flow. Returns the conversation id to open, or null.
Future<String?> showNewConversationSheet(BuildContext context) =>
    showSheet<String>(context, (_) => const NewConversationSheet());

class NewConversationSheet extends ConsumerStatefulWidget {
  const NewConversationSheet({super.key});
  @override
  ConsumerState<NewConversationSheet> createState() => _NewConversationState();
}

class _NewConversationState extends ConsumerState<NewConversationSheet> {
  int _tab = 0; // 0 existing, 1 new contact
  bool _template = false;
  final _search = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  Future<List<CustomerLite>>? _customers;
  CustomerLite? _customer;
  Future<List<MessageTemplate>>? _templates;
  MessageTemplate? _picked;
  bool _busy = false;
  String? _error, _phoneError;

  @override
  void initState() {
    super.initState();
    _customers = ref.read(chatsRepositoryProvider).customers();
  }

  @override
  void dispose() {
    _search.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool _phoneOk(String s) =>
      RegExp(r'^0?5\d[- ]?\d{7}$|^\+?972[- ]?5\d[- ]?\d{7}$')
          .hasMatch(s.trim());

  void _next() {
    if (_tab == 0) {
      final cu = _customer;
      if (cu?.chatId != null) return Navigator.of(context).pop(cu!.chatId);
    } else if (!_phoneOk(_phone.text)) {
      return setState(() => _phoneError = 'נא להזין מספר טלפון נייד תקין');
    }
    setState(() {
      _template = true;
      _phoneError = null;
      _templates = ref.read(chatsRepositoryProvider).templates();
    });
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final name = _tab == 0 ? _customer!.name : _name.text.trim();
    try {
      final id = await ref
          .read(chatsRepositoryProvider)
          .startWithTemplate(
            template: _picked!,
            values: [
              name.split(' ').first,
              ...List.filled((_picked!.params.length - 1).clamp(0, 9), ''),
            ].take(_picked!.params.length).toList(),
            customerId: _tab == 0 ? _customer!.id : null,
            phone: _tab == 1 ? _phone.text.trim() : null,
            customerName: _tab == 1 ? name : null,
          );
      await ref.read(chatListProvider.notifier).refresh();
      if (mounted) Navigator.of(context).pop(id);
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canNext = _tab == 0
        ? _customer != null
        : _name.text.trim().isNotEmpty && _phone.text.trim().isNotEmpty;
    return SheetFrame(
      title: 'שיחה חדשה',
      footer: SheetActions(
        primaryLabel: _template
            ? 'שליחה ופתיחת שיחה'
            : (_tab == 0 && _customer?.chatId != null
                  ? 'פתיחת השיחה'
                  : 'המשך לבחירת תבנית'),
        onPrimary: _template
            ? (_picked == null || _busy ? null : _send)
            : (canNext ? _next : null),
        secondaryLabel: _template ? 'חזרה' : 'ביטול',
        onSecondary: () => _template
            ? setState(() => _template = false)
            : Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null) ...[
            AppBanner(message: _error!, tone: FeedbackTone.danger),
            const SizedBox(height: Space.lg),
          ],
          if (!_template) ...[
            AppSegmentedControl(
              options: const ['לקוח/ה קיים/ת', 'איש קשר חדש'],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: Space.lg),
            if (_tab == 0) ...[
              AppSearchField(
                hint: 'חיפוש לפי שם או טלפון…',
                controller: _search,
                onChanged: (v) => setState(() {}),
              ),
              const SizedBox(height: Space.md),
              FutureBuilder<List<CustomerLite>>(
                future: _customers,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done)
                    return const Padding(
                      padding: EdgeInsets.all(Space.lg),
                      child: Center(child: AppSpinner()),
                    );
                  if (snap.hasError)
                    return const AppBanner(
                      message: 'לא הצלחנו לטעון את הלקוחות.',
                      tone: FeedbackTone.danger,
                    );
                  final q = _search.text.trim().toLowerCase();
                  final rows = [
                    for (final x in snap.data!)
                      if (q.isEmpty ||
                          x.name.toLowerCase().contains(q) ||
                          x.phone
                              .replaceAll('-', '')
                              .contains(q.replaceAll('-', '')))
                        x,
                  ];
                  if (rows.isEmpty)
                    return Padding(
                      padding: const EdgeInsets.all(Space.lg),
                      child: Text(
                        'לא נמצאו לקוחות',
                        style: AppText.bodySmall.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    );
                  return Column(
                    children: [
                      for (final x in rows)
                        _OptionTile(
                          title: x.name,
                          subtitle: x.phone,
                          selected: _customer?.id == x.id,
                          leading: AppAvatar(
                            initials: initialsOf(x.name),
                            size: AvatarSize.small,
                          ),
                          onTap: () => setState(() => _customer = x),
                        ),
                    ],
                  );
                },
              ),
            ] else ...[
              AppTextField(
                label: 'שם מלא של הלקוח/ה *',
                hint: 'למשל: דניאל כהן',
                controller: _name,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: Space.md),
              AppTextField(
                label: 'מספר טלפון (WhatsApp) *',
                hint: '050-000-0000',
                ltr: true,
                keyboardType: TextInputType.phone,
                controller: _phone,
                errorText: _phoneError,
                onChanged: (_) => setState(() => _phoneError = null),
              ),
              const SizedBox(height: Space.md),
              Text(
                'ייווצר כרטיס לקוח/ה עם השם והטלפון, ושם הלקוח/ה ישובץ אוטומטית בתבנית.',
                style: AppText.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ] else ...[
            Row(
              children: [
                AppAvatar(
                  initials: initialsOf(
                    _tab == 0 ? _customer!.name : _name.text,
                  ),
                  size: AvatarSize.small,
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(
                    _tab == 0 ? _customer!.name : _name.text,
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                  ),
                ),
                AppButton(
                  label: 'החלפה',
                  style: AppButtonStyle.tertiary,
                  size: AppButtonSize.small,
                  onPressed: () => setState(() => _template = false),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            const AppBanner(
              message: 'אין חלון 24 שעות פעיל מול הלקוח/ה. ההודעה תישלח כתבנית מאושרת.',
            ),
            const SizedBox(height: Space.lg),
            FutureBuilder<List<MessageTemplate>>(
              future: _templates,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done)
                  return const Padding(
                    padding: EdgeInsets.all(Space.lg),
                    child: Center(child: AppSpinner()),
                  );
                if (snap.hasError)
                  return const AppBanner(
                    message: 'לא הצלחנו לטעון את התבניות.',
                    tone: FeedbackTone.danger,
                  );
                final list = snap.data!;
                if (list.isEmpty)
                  return const AppBanner(
                    message: 'אין תבניות מאושרות.',
                    tone: FeedbackTone.warning,
                  );
                return Column(
                  children: [
                    for (final t in list)
                      _OptionTile(
                        title: t.displayName,
                        subtitle: t.name,
                        selected: _picked?.name == t.name,
                        onTap: () => setState(() => _picked = t),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────── 6. gallery ─────────────

Future<void> showGallerySheet(
  BuildContext context, {
  required List<ChatMessage> messages,
}) => showSheet<void>(
  context,
  (_) => InspirationGallerySheet(messages: messages),
);

class InspirationGallerySheet extends StatefulWidget {
  const InspirationGallerySheet({super.key, required this.messages});
  final List<ChatMessage> messages;
  @override
  State<InspirationGallerySheet> createState() => _GalleryState();
}

class _GalleryState extends State<InspirationGallerySheet> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cat = _tab == 0
        ? MediaCategory.inspiration
        : MediaCategory.verification;
    final items = [
      for (final m in widget.messages)
        if (m.isImage && m.mediaCategory == cat) m,
    ];
    return SheetFrame(
      title: 'תמונות מהשיחה',
      body: Column(
        children: [
          AppSegmentedControl(
            options: const ['תמונות השראה', 'אסמכתות'],
            selectedIndex: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: Space.lg),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xxl),
              child: Text(
                _tab == 0
                    ? 'אין תמונות השראה בשיחה הזאת'
                    : 'אין אסמכתות בשיחה הזאת',
                style: AppText.bodySmall.copyWith(color: c.textSecondary),
              ),
            )
          else
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: Space.sm,
              crossAxisSpacing: Space.sm,
              children: [
                for (final m in items)
                  Container(
                    decoration: BoxDecoration(
                      color: c.bgSubtle,
                      borderRadius: Radii.circular(Radii.md),
                      border: Border.all(color: c.borderDefault),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: m.mediaUrl != null && m.mediaUrl!.startsWith('http')
                        ? Image.network(
                            m.mediaUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                Icon(AppIcons.image, color: c.iconSecondary),
                          )
                        : Icon(
                            _tab == 0 ? AppIcons.image : AppIcons.fileText,
                            color: c.iconSecondary,
                            size: 32,
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// ───────────── 7. overflow menu ─────────────

/// The thread header's "more" menu.
Future<void> showThreadOverflow(
  BuildContext context,
  WidgetRef ref, {
  required ThreadState thread,
  required bool admin,
}) {
  final chat = thread.chat;
  final windowClosed = !chat.windowOpen(DateTime.now());
  return showAppActionSheet(
    context,
    entries: [
      AppMenuEntry(
        label: 'הצהרת בריאות',
        icon: AppIcons.fileText,
        onSelected: () => showHealthSheet(
          context,
          chatId: chat.id,
          appointment: thread.appointment,
          customerName: chat.customerName,
        ),
      ),
      AppMenuEntry(
        label: 'תמונות ומסמכים',
        icon: AppIcons.image,
        onSelected: () => showGallerySheet(context, messages: thread.messages),
      ),
      if (windowClosed)
        AppMenuEntry(
          label: 'שליחת תבנית מאושרת',
          icon: AppIcons.mail,
          onSelected: () => showSendTemplateSheet(
            context,
            chatId: chat.id,
            customerName: chat.customerName,
          ),
        ),
      AppMenuEntry(
        label: 'פתיחה בוואטסאפ',
        icon: AppIcons.link,
        onSelected: () => ref
            .read(urlOpenerProvider)
            .open(
              Uri.parse(
                'https://wa.me/${chat.customerPhone.replaceAll(RegExp(r'[^0-9]'), '').replaceFirst(RegExp(r'^0'), '972')}',
              ),
            ),
      ),
      AppMenuEntry(
        label: 'רמת הבוט בשיחה',
        icon: AppIcons.bot,
        onSelected: () => showBotLevelSheet(
          context,
          ref,
          chatId: chat.id,
          current: chat.botLevelOverride,
        ),
      ),
      if (admin)
        AppMenuEntry(
          label: 'איפוס שיחת הבוט',
          icon: AppIcons.refresh,
          onSelected: () async {
            final ok = await showAppDialog(
              context,
              title: 'לאפס את שיחת הבוט?',
              body: 'הבוט יתחיל את השיחה מחדש ולא יזכור מה נאמר עד עכשיו. ההודעות נשארות בהיסטוריה.',
              confirmLabel: 'איפוס',
              cancelLabel: 'ביטול',
              destructive: true,
            );
            if (ok != true || !context.mounted) return;
            final err = await _thread(
              ref,
              chat.id,
            ).run((r) => r.resetBot(chat.id));
            if (context.mounted)
              AppToast.show(
                context,
                err ?? 'שיחת הבוט אופסה',
                tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
              );
          },
        ),
    ],
  );
}

// ───────────── 7b. the bot's level in this conversation ─────────────

const _levelFollowStudio = 'studio';

/// How free the new bot engine is in this one conversation: as the studio set it, or off, supervised, free. The sheet
/// marks the level the conversation has now (`botLevelOverride`; none means the studio's).
Future<void> showBotLevelSheet(
  BuildContext context,
  WidgetRef ref, {
  required String chatId,
  BotLevel? current,
}) async {
  // A choice made in this session is newer than the conversation the screen loaded.
  final known = ref.read(botLevelChoiceProvider);
  final selected =
      (known.containsKey(chatId) ? known[chatId] : current)?.wire ??
      _levelFollowStudio;
  final picked = await showAppOptionsSheet<String>(
    context,
    title: 'רמת הבוט בשיחה הזאת',
    selected: selected,
    options: const [
      AppOption(_levelFollowStudio, 'לפי הגדרת הסטודיו'),
      AppOption('off', 'כבוי · הצוות עונה'),
      AppOption('supervised', 'בפיקוח · הבוט מכין טיוטה והצוות שולח'),
      AppOption('free', 'חופשי · הבוט שולח בעצמו'),
    ],
  );
  if (picked == null || !context.mounted) return;
  final level = picked == _levelFollowStudio
      ? null
      : BotLevel.values.firstWhere((l) => l.wire == picked);
  final err = await ref
      .read(botLevelChoiceProvider.notifier)
      .set(chatId, level);
  if (!context.mounted) return;
  AppToast.show(
    context,
    err ??
        (level == null
            ? 'השיחה חזרה לרמה של הסטודיו'
            : 'רמת הבוט בשיחה עודכנה'),
    tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
  );
}

// ───────────── 8. health declaration ─────────────

Future<void> showHealthSheet(
  BuildContext context, {
  required String chatId,
  required AppointmentBrief? appointment,
  required String customerName,
}) => showSheet<void>(
  context,
  (_) => HealthDeclarationSheet(
    chatId: chatId,
    appointment: appointment,
    customerName: customerName,
  ),
);

class HealthDeclarationSheet extends ConsumerStatefulWidget {
  const HealthDeclarationSheet({
    super.key,
    required this.chatId,
    required this.appointment,
    required this.customerName,
  });
  final String chatId;
  final AppointmentBrief? appointment;
  final String customerName;
  @override
  ConsumerState<HealthDeclarationSheet> createState() => _HealthState();
}

class _HealthState extends ConsumerState<HealthDeclarationSheet> {
  bool _busy = false;

  Future<void> _resend() async {
    setState(() => _busy = true);
    final err = await _thread(
      ref,
      widget.chatId,
    ).run((r) => r.resendHealthDeclaration(widget.chatId));
    if (!mounted) return;
    Navigator.of(context).pop();
    AppToast.show(
      context,
      err ?? 'הקישור נשלח שוב ללקוח',
      tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final h = widget.appointment?.health;
    final signed = h?.signed == true;
    return SheetFrame(
      title: 'הצהרת בריאות · ${widget.customerName}',
      body: signed
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label:
                          'נחתמה${h!.signedAt == null ? '' : ' ב-${h.signedAt!.toLocal().day}.${h.signedAt!.toLocal().month}'}',
                      tone: StatusTone.success,
                    ),
                  ],
                ),
                const SizedBox(height: Space.lg),
                if ((h.allergies ?? '').isNotEmpty) ...[
                  AppBanner(message: h.allergies!, tone: FeedbackTone.danger),
                  const SizedBox(height: Space.lg),
                ],
                if ((h.medicalNotes ?? '').isNotEmpty) ...[
                  AppBanner(
                    message: h.medicalNotes!,
                    tone: FeedbackTone.warning,
                  ),
                  const SizedBox(height: Space.lg),
                ],
                for (final e in h.answers.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.key,
                          style: AppText.bodySmall.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                        Text(
                          e.value,
                          style: AppText.labelLarge.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            )
          : Column(
              children: [
                const AppEmptyState(
                  icon: AppIcons.fileText,
                  title: 'ההצהרה עדיין לא מולאה',
                  description:
                      'הקישור נשלח ללקוח. השיחה תתקדם לבד כשהטופס יתקבל.',
                ),
                const SizedBox(height: Space.lg),
                AppButton(
                  label: 'שליחת הקישור שוב',
                  style: AppButtonStyle.secondary,
                  loading: _busy,
                  onPressed: _busy ? null : _resend,
                  expand: true,
                ),
              ],
            ),
    );
  }
}

// ───────────── 9–11. confirm dialogs ─────────────

/// Runs [action] after the user confirms the dialog, then toasts the result.
Future<void> _confirmThen(
  BuildContext context,
  WidgetRef ref,
  String chatId, {
  required String title,
  required String body,
  required String confirm,
  String cancel = 'חזרה',
  bool destructive = false,
  required Future<void> Function(ChatsRepository) action,
  required String ok,
}) async {
  final yes = await showAppDialog(
    context,
    title: title,
    body: body,
    confirmLabel: confirm,
    cancelLabel: cancel,
    destructive: destructive,
  );
  if (yes != true || !context.mounted) return;
  final err = await _thread(ref, chatId).run(action);
  if (context.mounted)
    AppToast.show(
      context,
      err ?? ok,
      tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
    );
}

Future<void> confirmCancelAppointment(
  BuildContext context,
  WidgetRef ref, {
  required String chatId,
  String? appointmentId,
}) => _confirmThen(
  context,
  ref,
  chatId,
  title: 'לבטל את התור?',
  body: 'המשבצת ביומן תתפנה, והלקוח יקבל הודעה שהתור בוטל.',
  confirm: 'ביטול התור',
  destructive: true,
  action: (r) => r.confirmCancellation(chatId, appointmentId: appointmentId),
  ok: 'התור בוטל',
);

Future<void> confirmDepositWithoutReceipt(
  BuildContext context,
  WidgetRef ref, {
  required String chatId,
}) => _confirmThen(
  context,
  ref,
  chatId,
  title: 'לאשר מקדמה בלי אסמכתה?',
  body: 'לא נמצאה בשיחה תמונה של אסמכתה. האישור מסמן את המקדמה כשולמה ושולח ללקוח אישור סופי עם מועד התור.',
  confirm: 'אישור בכל זאת',
  action: (r) => r.confirmDeposit(chatId),
  ok: 'המקדמה אושרה',
);

/// The slot collides with another appointment: approve anyway, or pick another time (the calendar).
Future<void> resolveSlotConflict(
  BuildContext context,
  WidgetRef ref, {
  required String chatId,
  required String? appointmentId,
}) async {
  final anyway = await showAppDialog(
    context,
    title: 'המועד מתנגש עם תור אחר',
    body: 'ביומן יש כבר תור באותו מועד. לאשר את המועד בכל זאת, או לבחור מועד חלופי?',
    confirmLabel: 'אישור המועד בכל זאת',
    cancelLabel: 'בחירת מועד חלופי',
    destructive: true,
  );
  if (!context.mounted) return;
  if (anyway == true && appointmentId != null) {
    final err = await _thread(
      ref,
      chatId,
    ).run((r) => r.confirmSlot(appointmentId));
    if (context.mounted)
      AppToast.show(
        context,
        err ?? 'המועד אושר',
        tone: err == null ? FeedbackTone.success : FeedbackTone.danger,
      );
  } else if (anyway == false) {
    context.push('/calendar');
  }
}

// ───────────── 5. why the bot called the staff ─────────────

Future<void> showStaffReasonSheet(BuildContext context, StaffReason reason) =>
    showSheet<void>(context, (_) => StaffReasonSheet(reason: reason));

/// Says why the bot handed the conversation over: what kind of case it is, what the bot wrote, what the customer said.
class StaffReasonSheet extends StatelessWidget {
  const StaffReasonSheet({super.key, required this.reason});
  final StaffReason reason;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget section(String label, String text, {bool quote = false}) => Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetLabel(label),
          if (quote)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Space.md),
              decoration: BoxDecoration(
                color: c.bgSurface,
                borderRadius: Radii.circular(Radii.md),
                border: Border.all(color: c.borderDefault),
              ),
              child: Text(
                text,
                style: AppText.bodyMedium.copyWith(color: c.textPrimary),
              ),
            )
          else
            Text(
              text,
              style: AppText.bodyMedium.copyWith(color: c.textSecondary),
            ),
        ],
      ),
    );

    return SheetFrame(
      title: reason.label,
      footer: SheetActions(
        primaryLabel: 'סגירה',
        onPrimary: () => Navigator.of(context).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          section('מה זה אומר', reason.explanation),
          section('מה הבוט כתב לצוות', reason.botNote ?? 'הבוט לא הוסיף הסבר.'),
          if (reason.lastCustomerMessage != null)
            section(
              'ההודעה האחרונה של הלקוח',
              reason.lastCustomerMessage!,
              quote: true,
            ),
        ],
      ),
    );
  }
}
