import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/widgets/team_sheet.dart';
import '../data/template_wording_models.dart';
import '../../team/logic/team_format.dart' show fullDate;
import '../logic/settings_format.dart' show isolateLatin;
import '../logic/wording_rules.dart';
import 'bot_sheets.dart' show BotEditorBody, BotPreviewPanel;

/// The sheets of a template's page: the editor of a new wording, and one wording to read and act on.

/// Writes a new wording and sends it through [onSubmit]. The sheet stays open while it is sent, shows the server's
/// refusal under the field with the text kept, and closes with true once Meta has it.
Future<bool?> showWordingEditorSheet(
  BuildContext context, {
  required WordingTemplate template,
  required WordingLanguage language,
  required String initial,
  bool replaces = true,
  required String Function(String body) preview,
  required Future<void> Function(String body) onSubmit,
}) => showTeamSheet<bool>(
  context,
  (_) => WordingEditorSheet(
    template: template,
    language: language,
    initial: initial,
    replaces: replaces,
    preview: preview,
    onSubmit: onSubmit,
  ),
  dialogWidth: BotEditorBody.dialogWidth,
);

class WordingEditorSheet extends StatefulWidget {
  const WordingEditorSheet({
    super.key,
    required this.template,
    required this.language,
    required this.initial,
    this.replaces = true,
    required this.preview,
    required this.onSubmit,
  });

  final WordingTemplate template;
  final WordingLanguage language;

  /// What the field starts with: the wording customers get now, so a change is an edit and not a blank page.
  final String initial;

  /// Customers get a wording of this template now, which the new one will replace once approved.
  final bool replaces;

  /// The wording as the customer reads it, with sample values.
  final String Function(String body) preview;
  final Future<void> Function(String body) onSubmit;

  @override
  State<WordingEditorSheet> createState() => _WordingEditorSheetState();
}

class _WordingEditorSheetState extends State<WordingEditorSheet> {
  late final _ctrl = TextEditingController(text: widget.initial);
  var _sending = false;

  /// What the server (or Meta through it) said about the last try; cleared by the next keystroke.
  String? _refusal;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get _unchanged => tidyWording(_ctrl.text) == tidyWording(widget.initial);

  void _insert(String key) {
    final sel = _ctrl.selection;
    final at = sel.isValid ? sel.start : _ctrl.text.length;
    final end = sel.isValid ? sel.end : _ctrl.text.length;
    final variable = '{$key}';
    _ctrl.value = TextEditingValue(
      text: _ctrl.text.replaceRange(at, end, variable),
      selection: TextSelection.collapsed(offset: at + variable.length),
    );
    setState(() => _refusal = null);
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _refusal = null;
    });
    try {
      await widget.onSubmit(tidyWording(_ctrl.text));
      if (mounted) Navigator.of(context).pop(true);
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _refusal = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = widget.template;
    final problem = wordingProblem(_ctrl.text, t.variables);
    final salesWord = salesWordIn(_ctrl.text);
    final english = widget.language == WordingLanguage.en;
    return TeamSheetFrame(
      title: english ? 'נוסח חדש באנגלית' : 'נוסח חדש',
      subtitle: '${t.label} · ${t.when}',
      onClose: _sending ? null : () => Navigator.of(context).pop(),
      body: BotEditorBody(
        field: [
          AppTextArea(
            label: 'הנוסח',
            controller: _ctrl,
            maxLength: wordingMaxLength,
            minLines: 4,
            maxLines: 10,
            ltr: english,
            enabled: !_sending,
            errorText: _refusal ?? (_ctrl.text.trim().isEmpty ? null : problem),
            helper: _ctrl.text.trim().isEmpty
                ? 'כתבו את ההודעה כמו שהלקוח יקבל אותה.'
                : _unchanged
                ? 'אחרי שינוי בנוסח אפשר לשלוח אותו לאישור.'
                : null,
            onChanged: (_) => setState(() => _refusal = null),
          ),
          if (t.variables.isNotEmpty) ...[
            Text('הוספה במקום הסמן', style: AppText.caption.copyWith(color: c.textSecondary)),
            AppActionChoices(actions: [for (final v in t.variables) (v.label, () => _insert(v.key))]),
          ],
          if (salesWord != null)
            context.onDesk
                ? AppBanner(
                    title: 'המילה "$salesWord" נשמעת למטא כמו שיווק',
                    message: 'נוסח שמטא מסווגת כשיווקי לא נשלח ללקוחות.',
                    tone: FeedbackTone.warning,
                  )
                : AppBanner(
                    message: 'המילה "$salesWord" נשמעת למטא כמו שיווק. נוסח שמטא מסווגת כשיווקי לא נשלח ללקוחות.',
                    tone: FeedbackTone.warning,
                  ),
        ],
        preview: [
          if (_ctrl.text.trim().isNotEmpty) ...[
            Text('כך הלקוח יראה', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
            BotPreviewPanel(
              children: [
                MessageBubble(
                  text: widget.preview(tidyWording(_ctrl.text)),
                  sender: MessageSender.bot,
                  senderLabel: 'תבנית',
                  time: '10:00',
                ),
              ],
            ),
          ],
        ],
        under: [
          Text(
            'מטא מאשרת כאן רק הודעות שירות: עדכון על התור או על הבקשה של הלקוח, בלי מבצעים, הטבות או פנייה שיווקית. '
            '${widget.replaces ? 'עד שהנוסח מאושר, הלקוחות ממשיכים לקבל את הנוסח הנוכחי.' : 'אחרי האישור התבנית נשלחת בנוסח הזה.'}',
            style: AppText.bodySmall.copyWith(color: c.textSecondary),
          ),
        ],
      ),
      footer: SheetActions(
        primaryLabel: _sending ? (context.onDesk ? 'שולחים למטא…' : 'שולח למטא…') : 'שליחה לאישור של מטא',
        loading: _sending,
        onPrimary: problem == null && !_unchanged ? _send : null,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(),
      ),
    );
  }
}

/// What staff chose to do with a wording they opened.
enum WordingAction { use, rewrite, delete }

/// One wording (or the original, when [wording] is null) to read in full, with what can be done with it.
/// [actions] are the ones this viewer may take now; the first is the main button.
Future<WordingAction?> showWordingSheet(
  BuildContext context, {
  required String title,
  required String text,
  TemplateWording? wording,
  required List<WordingAction> actions,
}) => showTeamSheet<WordingAction>(
  context,
  (sheetContext) {
    final main = actions.firstOrNull;
    final other = actions.length > 1 ? actions[1] : null;
    void close([WordingAction? a]) => Navigator.of(sheetContext).pop(a);
    return TeamSheetFrame(
      title: title,
      subtitle: wording == null ? 'הנוסח שהתבנית אושרה איתו במטא.' : wordingDates(wording),
      onClose: close,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          if (wording != null && wordingNote(wording) != null)
            sheetContext.onDesk
                ? WordingRefusal(wording)
                : AppBanner(
                    message: wordingNote(wording)!,
                    tone: wording.state == WordingState.rejected ? FeedbackTone.danger : FeedbackTone.warning,
                  ),
          BotPreviewPanel(
            children: [MessageBubble(text: text, sender: MessageSender.bot, senderLabel: 'תבנית', time: '10:00')],
          ),
        ],
      ),
      footer: main == null
          ? SheetActions(primaryLabel: 'סגירה', onPrimary: close)
          : SheetActions(
              primaryLabel: wordingActionLabel(main, original: wording == null),
              destructive: main == WordingAction.delete,
              onPrimary: () => close(main),
              secondaryLabel: other == null ? 'סגירה' : wordingActionLabel(other, original: wording == null),
              onSecondary: () => close(other),
            ),
    );
  },
);

String wordingActionLabel(WordingAction a, {bool original = false}) => switch (a) {
  WordingAction.use => original ? 'חזרה לנוסח המקורי' : 'שימוש בנוסח הזה',
  WordingAction.rewrite => 'ניסוח מחדש',
  WordingAction.delete => 'מחיקת הנוסח',
};

/// What a wording is called on its row and its sheet.
String wordingTitle(TemplateWording w) => switch (w.state) {
  WordingState.waiting => 'נוסח שממתין לאישור',
  WordingState.approved => 'נוסח מאושר',
  WordingState.marketing => 'נוסח שסווג כשיווקי',
  WordingState.rejected => 'נוסח שלא אושר',
  WordingState.stopped => 'נוסח שנעצר במטא',
};

/// "נשלח למטא ב-23 בדצמבר 2026 · נועה".
String wordingDates(TemplateWording w) {
  final by = (w.submittedByName ?? '').isEmpty ? '' : ' · ${w.submittedByName}';
  return 'נשלח למטא ב-${fullDate(w.submittedAt.toLocal())}$by';
}

/// Why a wording is not sent, when it is not; null for one that can be.
String? wordingNote(TemplateWording w) => switch (w.state) {
  WordingState.rejected => 'מטא לא אישרה את הנוסח: ${w.reason ?? 'מטא לא מסרה סיבה'}.',
  WordingState.marketing =>
    'מטא סיווגה את הנוסח כשיווקי, ולכן הוא לא נשלח. נוסח שעובר הוא עדכון על התור או הבקשה של הלקוח, בלי מבצעים, הטבות או פנייה שיווקית.',
  WordingState.stopped => 'מטא עצרה את הנוסח הזה או מחקה אותו, ולכן הוא לא נשלח.',
  WordingState.waiting || WordingState.approved => null,
};

/// Why a wording is not sent, on a computer: what happened as the line above, and the reason or what to do under it.
class WordingRefusal extends StatelessWidget {
  const WordingRefusal(this.wording, {super.key});

  final TemplateWording wording;

  @override
  Widget build(BuildContext context) => switch (wording.state) {
    WordingState.rejected => AppBanner(
      title: 'מטא לא אישרה את הנוסח',
      message: '${isolateLatin((wording.reason ?? 'מטא לא מסרה סיבה').replaceFirst(RegExp(r'\.$'), ''))}.',
      tone: FeedbackTone.danger,
    ),
    WordingState.marketing => const AppBanner(
      title: 'מטא סיווגה את הנוסח כשיווקי, ולכן הוא לא נשלח',
      message: 'נוסח שעובר הוא עדכון על התור או הבקשה של הלקוח, בלי מבצעים, הטבות או פנייה שיווקית.',
      tone: FeedbackTone.warning,
    ),
    WordingState.stopped => const AppBanner(
      title: 'הנוסח לא נשלח',
      message: 'מטא עצרה אותו או מחקה אותו.',
      tone: FeedbackTone.warning,
    ),
    WordingState.waiting || WordingState.approved => const SizedBox.shrink(),
  };
}
