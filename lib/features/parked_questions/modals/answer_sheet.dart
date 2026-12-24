import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart' show Space;
import '../../../ui/ui.dart';
import '../../bot_cards/logic/bot_card_format.dart' show botCardSince;
import '../../chats/data/chat_models.dart' show ChatLanguage, ChatMessage;
import '../../chats/logic/client_id.dart';
import '../../chats/modals/chat_modals.dart' show showSendTemplateSheet;
import '../../chats/modals/sheet_frame.dart';
import '../../settings/state/settings_state.dart' show faqProvider;
import '../data/parked_question_models.dart';
import '../logic/parked_format.dart';
import '../state/parked_questions_state.dart';

/// Opens the answer sheet of a parked question. The answer goes to the customer from the sheet; the bot keeps the
/// conversation. After 24 hours WhatsApp takes only a template: the sheet offers one, then to mark the question answered.
/// [onSent]: opened from the question's conversation, which shows the sent answer at once.
Future<void> answerParkedQuestion(BuildContext context, WidgetRef ref, ParkedQuestion q, {AnswerSent? onSent}) async {
  final outcome = await showSheet<_Outcome>(context, (sheet) => _answerSheet(sheet, q, onSent));
  if (!context.mounted) return;
  switch (outcome) {
    case _Outcome.sent:
      AppToast.show(context, answerSent, tone: FeedbackTone.success);
    case _Outcome.template:
      await templateForQuestion(context, ref, q);
    case null:
  }
}

const answerSent = 'התשובה נשלחה';

/// After 24 hours: a template to the customer, then whether that answered the question.
Future<void> templateForQuestion(BuildContext context, WidgetRef ref, ParkedQuestion q, {void Function(String message, FeedbackTone tone)? notify}) async {
  final sent = await showSendTemplateSheet(
    context,
    chatId: q.conversationId,
    customerName: q.displayName,
    language: q.english ? ChatLanguage.en : ChatLanguage.he,
  );
  if (sent != true || !context.mounted) return;
  final mark = await showAppDialog(
    context,
    title: 'לסמן שהשאלה נענתה?',
    body: 'השאלה "${q.question}" תרד מהרשימה.',
    confirmLabel: 'לסמן כנענתה',
    cancelLabel: 'לא עכשיו',
  );
  if (mark == true && context.mounted) await resolveParkedQuestion(context, ref, q, ParkedResolution.answeredInChat, notify: notify);
}

/// "כבר ענינו" and "לא צריך תשובה": closes a question without sending, and says so. [notify] says it where [context] leaves
/// with the question.
Future<void> resolveParkedQuestion(
  BuildContext context,
  WidgetRef ref,
  ParkedQuestion q,
  ParkedResolution how, {
  void Function(String message, FeedbackTone tone)? notify,
}) async {
  final err = await ref.read(parkedQuestionsProvider.notifier).resolve(q, how);
  final message = err ?? (how == ParkedResolution.notNeeded ? 'השאלה נסגרה' : 'השאלה סומנה כנענתה');
  final tone = err == null ? FeedbackTone.success : FeedbackTone.danger;
  if (notify != null) return notify(message, tone);
  if (context.mounted) AppToast.show(context, message, tone: tone);
}

/// Takes the answer that was just sent, for the open conversation to show it before the live stream brings it.
typedef AnswerSent = void Function(ChatMessage sent);

/// The other ways to close a question, from the arrow of its strip or its row. In its conversation ([inThread]) there
/// is no way "to the conversation".
Future<void> showParkedQuestionActions(
  BuildContext context,
  WidgetRef ref,
  ParkedQuestion q, {
  bool inThread = false,
  AnswerSent? onSent,
}) => showAppActionSheet(
  context,
  title: q.question,
  subtitle: [q.displayName, botCardSince(q.createdAt, DateTime.now()), ?requestLine(q.request)].join(' · '),
  entries: [
    AppMenuEntry(label: 'לענות', icon: AppIcons.send, onSelected: () => answerParkedQuestion(context, ref, q, onSent: onSent)),
    AppMenuEntry(
      label: 'כבר ענינו',
      icon: AppIcons.check,
      onSelected: () => resolveParkedQuestion(context, ref, q, ParkedResolution.answeredInChat),
    ),
    AppMenuEntry(
      label: 'לא צריך תשובה',
      icon: AppIcons.close,
      onSelected: () => resolveParkedQuestion(context, ref, q, ParkedResolution.notNeeded),
    ),
    if (!inThread)
      AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: () => context.push('${Paths.chats}/${q.conversationId}')),
  ],
);

enum _Outcome { sent, template }

Widget _answerSheet(BuildContext sheet, ParkedQuestion q, AnswerSent? onSent) => AnswerForm(
  question: q,
  onSent: onSent,
  onDone: () {
    if (sheet.mounted) Navigator.of(sheet).pop(_Outcome.sent);
  },
  layout: (context, form) => SheetFrame(
    title: 'תשובה ללקוח',
    footer: form.windowClosed
        ? SheetActions(
            primaryLabel: sendTemplate,
            onPrimary: () => Navigator.of(context).pop(_Outcome.template),
            secondaryLabel: 'ביטול',
            onSecondary: () => Navigator.of(context).pop(),
          )
        : SheetActions(
            primaryLabel: form.busy ? (context.onDesk ? 'שולחים…' : 'שולח...') : sendAnswer,
            onPrimary: form.send,
            secondaryLabel: 'ביטול',
            onSecondary: () => Navigator.of(context).pop(),
          ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.md,
      children: [AskedQuestion(question: q), ...form.fields],
    ),
  ),
);

const sendAnswer = 'לשלוח ללקוח';
const sendTemplate = 'שליחת תבנית';

/// What the customer asked, when, how often and in which booking.
class AskedQuestion extends StatelessWidget {
  const AskedQuestion({super.key, required this.question, this.strong = false});

  final ParkedQuestion question;

  /// See [QuotedText.strong].
  final bool strong;

  @override
  Widget build(BuildContext context) => QuotedText(
    label: '${question.displayName} שאל/ה:',
    text: question.customerWords ?? question.question,
    strong: strong,
    meta: [
      'נשאל ${botCardSince(question.createdAt, DateTime.now())}',
      if (question.askCount > 1) 'שאל/ה ${question.askCount} פעמים',
      ?requestLine(question.request),
    ].join(' · '),
  );
}

/// What [AnswerForm] hands to whatever shows it: the sheet, or the open decision on a computer.
class AnswerFormParts {
  const AnswerFormParts({required this.fields, required this.windowClosed, required this.busy, required this.send});

  /// Without what was asked ([AskedQuestion]), which stands before them.
  final List<Widget> fields;

  /// WhatsApp takes only a template now: [fields] say so, and there is nothing to send.
  final bool windowClosed;
  final bool busy;

  /// Null while there is nothing to send or the answer is on its way.
  final VoidCallback? send;
}

/// The answer: a field that starts with "לגבי <נושא>: ", answers from the FAQ, and an explicit choice to save the answer as
/// a frequent question (never checked for you: not every question is a frequent one).
class AnswerForm extends ConsumerStatefulWidget {
  const AnswerForm({super.key, required this.question, required this.layout, required this.onDone, this.onGone, this.onSent});

  final ParkedQuestion question;
  final Widget Function(BuildContext context, AnswerFormParts form) layout;

  /// The answer went.
  final VoidCallback onDone;

  /// It failed and the form is no longer there to say so: another question was opened meanwhile, or, when this is set,
  /// somebody else answered first and the question left the list.
  final ValueChanged<String>? onGone;
  final AnswerSent? onSent;

  @override
  ConsumerState<AnswerForm> createState() => _AnswerFormState();
}

class _AnswerFormState extends ConsumerState<AnswerForm> {
  ParkedQuestion get q => widget.question;

  late final _text = TextEditingController(text: answerPrefix(q.topic));
  late final _faqQuestion = TextEditingController(text: q.question);

  /// Kept for the life of the sheet, so a retry after a lost connection is the same send.
  final _clientId = newClientId();
  bool _saveAsFaq = false;
  bool _busy = false;
  String? _error;
  late bool _windowClosed = !q.windowOpen(DateTime.now());

  @override
  void dispose() {
    _text.dispose();
    _faqQuestion.dispose();
    super.dispose();
  }

  bool get _valid {
    final t = _text.text.trim();
    return t.isNotEmpty && t != answerPrefix(q.topic).trim() && t.length <= 4096 && (!_saveAsFaq || _faqQuestion.text.trim().isNotEmpty);
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await ref
        .read(parkedQuestionsProvider.notifier)
        .answer(
          q,
          _text.text.trim(),
          clientId: _clientId,
          faqQuestion: _saveAsFaq ? _faqQuestion.text : null,
          onSent: widget.onSent,
        );
    if (err == null) return widget.onDone();
    final answered = err.code == 'parked_question_not_open';
    if (widget.onGone != null && (!mounted || answered)) return widget.onGone!(answered ? _messageOf(err)! : err.message);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err.code == 'whatsapp_window_closed') _windowClosed = true;
      _error = _messageOf(err);
    });
  }

  String? _messageOf(AppError e) => switch (e.code) {
    'whatsapp_window_closed' => null,
    'parked_question_not_open' => 'מישהו כבר ענה על השאלה הזו.',
    'conversation_blocked' => 'הלקוח חסום. אפשר לבטל את החסימה מהתפריט של השיחה.',
    'network' => 'אין חיבור. התשובה נשמרה כאן, אפשר לנסות שוב.',
    _ => e.message,
  };

  void _useFaq(String answer) {
    final prefix = answerPrefix(q.topic);
    final current = _text.text.trim();
    // An untouched field takes the answer after its prefix; a written one gets it on a new line.
    final next = current.isEmpty || current == prefix.trim() ? '$prefix$answer' : '$current\n$answer';
    setState(() => _text.value = TextEditingValue(text: next, selection: TextSelection.collapsed(offset: next.length)));
  }

  @override
  Widget build(BuildContext context) {
    final faq = rankFaq(ref.watch(faqProvider).value ?? const [], q, text: (e) => '${e.question} ${e.answer}');
    return widget.layout(
      context,
      AnswerFormParts(
        windowClosed: _windowClosed,
        busy: _busy,
        send: _valid && !_busy ? _send : null,
        fields: [
          if (_windowClosed)
            const AppBanner(message: 'עברו 24 שעות מההודעה האחרונה של הלקוח, אז וואטסאפ מאפשר לשלוח רק תבנית.', tone: FeedbackTone.warning)
          else ...[
            if (_error != null) AppBanner(message: _error!, tone: FeedbackTone.danger),
            if (q.english) const AppBanner(message: 'הלקוח כותב באנגלית. כדאי לענות באנגלית.', tone: FeedbackTone.info),
            AppTextArea(
              label: 'התשובה',
              helper: 'נשלחת ללקוח כמו שהיא כתובה, ובשמכם. הבוט ממשיך בהזמנה.',
              controller: _text,
              maxLength: 4096,
              minLines: 3,
              maxLines: 10,
              enabled: !_busy,
              onChanged: (_) => setState(() {}),
            ),
            if (faq.isNotEmpty)
              AppDropdown<String>(
                label: 'תשובה מהשאלות הנפוצות',
                hint: 'לבחור תשובה מוכנה',
                value: null,
                options: [for (final e in faq.take(8)) (e.question, e.answer)],
                onChanged: _busy ? null : (a) => a == null ? null : _useFaq(a),
              ),
            AppCheckbox(
              value: _saveAsFaq,
              label: 'לשמור כשאלה נפוצה, כדי שהבוט יענה לבד בפעם הבאה',
              onChanged: _busy ? null : (v) => setState(() => _saveAsFaq = v),
            ),
            if (_saveAsFaq)
              AppTextField(
                label: 'השאלה כפי שתופיע',
                controller: _faqQuestion,
                enabled: !_busy,
                onChanged: (_) => setState(() {}),
              ),
          ],
        ],
      ),
    );
  }
}
