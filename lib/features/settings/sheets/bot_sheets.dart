import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/widgets/team_sheet.dart';
import '../data/customer_bot_models.dart';
import '../data/settings_models.dart';
import '../logic/bot_journey.dart';
import '../logic/customer_bot_format.dart';

/// The sheets the "בוט לקוחות" pages open from a row: a wheel for a number, a field for a link or a short text, the
/// hold reminders, a fixed message to edit, and a template to read. Each returns the new value, or null when closed.

/// A number on a wheel ("48 שעות"). [choices] already holds the saved value.
Future<int?> showBotWheelSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<int> choices,
  required int current,
  required String Function(int) labelOf,
}) => showAppPickerSheet<int>(
  context,
  title: title,
  subtitle: subtitle,
  initial: current,
  confirmLabel: 'שמירה',
  bodyBuilder: (_, value, set) => SizedBox(
    height: wheelHeight,
    child: Stack(
      children: [
        const Positioned.fill(child: WheelBand()),
        WheelColumn(
          itemCount: choices.length,
          selectedIndex: choices.indexOf(value).clamp(0, choices.length - 1),
          kind: WheelKind.label,
          labelOf: (i) => labelOf(choices[i]),
          onChanged: (i) => set(choices[i]),
        ),
      ],
    ),
  ),
);

/// A link, a short text or an amount in one field. [check] returns the message to show under the field, or null.
Future<String?> showBotFieldSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  required String label,
  required String initial,
  String? hint,
  String? helper,
  bool ltr = false,
  bool multiline = false,
  bool currency = false,
  String? Function(String)? check,
}) => showTeamSheet<String>(
  context,
  (_) => _FieldSheet(
    title: title,
    subtitle: subtitle,
    label: label,
    initial: initial,
    hint: hint,
    helper: helper,
    ltr: ltr,
    multiline: multiline,
    currency: currency,
    check: check,
  ),
);

class _FieldSheet extends StatefulWidget {
  const _FieldSheet({
    required this.title,
    required this.subtitle,
    required this.label,
    required this.initial,
    required this.hint,
    required this.helper,
    required this.ltr,
    required this.multiline,
    required this.currency,
    required this.check,
  });

  final String title;
  final String? subtitle;
  final String label;
  final String initial;
  final String? hint;
  final String? helper;
  final bool ltr;
  final bool multiline;
  final bool currency;
  final String? Function(String)? check;

  @override
  State<_FieldSheet> createState() => _FieldSheetState();
}

class _FieldSheetState extends State<_FieldSheet> {
  late final _ctrl = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _save() {
    final error = widget.check?.call(_ctrl.text);
    if (error != null) return setState(() => _error = error);
    Navigator.of(context).pop(_ctrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    void changed(_) {
      if (_error != null) setState(() => _error = null);
    }

    return TeamSheetFrame(
      title: widget.title,
      subtitle: widget.subtitle,
      onClose: () => Navigator.of(context).pop(),
      body: widget.multiline
          ? AppTextArea(
              label: widget.label,
              hint: widget.hint,
              helper: widget.helper,
              controller: _ctrl,
              maxLength: 1000,
              errorText: _error,
              onChanged: changed,
            )
          : widget.currency
          ? AppTextField.currency(
              label: widget.label,
              hint: widget.hint,
              helper: widget.helper,
              controller: _ctrl,
              errorText: _error,
              onAmountChanged: changed,
            )
          : AppTextField(
              label: widget.label,
              hint: widget.hint,
              helper: widget.helper,
              controller: _ctrl,
              ltr: widget.ltr,
              keyboardType: widget.ltr ? TextInputType.url : null,
              errorText: _error,
              onChanged: changed,
              onSubmitted: (_) => _save(),
            ),
      footer: SheetActions(
        primaryLabel: 'שמירה',
        onPrimary: _save,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(),
      ),
    );
  }
}

/// The hold reminders: up to five hours after the hold starts, each before the hold runs out.
Future<List<int>?> showBotRemindersSheet(
  BuildContext context, {
  required List<int> current,
  required int holdHours,
}) => showTeamSheet<List<int>>(
  context,
  (_) => _RemindersSheet(current: current, holdHours: holdHours),
);

class _RemindersSheet extends StatefulWidget {
  const _RemindersSheet({required this.current, required this.holdHours});

  final List<int> current;
  final int holdHours;

  @override
  State<_RemindersSheet> createState() => _RemindersSheetState();
}

class _RemindersSheetState extends State<_RemindersSheet> {
  late final Set<int> _picked = {...widget.current};

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final choices = {
      ...reminderChoices.where((h) => h < widget.holdHours),
      ...widget.current,
    }.toList()..sort();
    return TeamSheetFrame(
      title: 'תזכורות ללקוח',
      subtitle:
          'כמה שעות אחרי תחילת השריון הלקוח מקבל תזכורת, אם משהו עדיין חסר. עד 5 תזכורות, כולן לפני שהשריון פג אחרי ${botHours(widget.holdHours)}.',
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final h in choices)
                AppChip(
                  label: 'אחרי ${botHours(h)}',
                  selected: _picked.contains(h),
                  onSelected: h >= widget.holdHours
                      ? null
                      : (on) => setState(() {
                          if (!on) {
                            _picked.remove(h);
                          } else if (_picked.length < 5) {
                            _picked.add(h);
                          }
                        }),
                ),
            ],
          ),
          Text(
            _picked.isEmpty ? 'בלי תזכורות' : botReminderList(_picked.toList()..sort()),
            style: AppText.bodySmall.copyWith(color: c.textSecondary),
          ),
        ],
      ),
      footer: SheetActions(
        primaryLabel: 'שמירה',
        onPrimary: () => Navigator.of(context).pop(_picked.toList()..sort()),
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.of(context).pop(),
      ),
    );
  }
}

/// A fixed text to edit: the field, its `{names}` as chips that go in at the cursor, and the customer's view of it.
Future<String?> showBotMessageSheet(
  BuildContext context, {
  required BotTextKey text,
  required String saved,
  required BotSample sample,
  bool canEdit = true,
}) => showTeamSheet<String>(
  context,
  (_) => BotMessageSheet(text: text, saved: saved, sample: sample, canEdit: canEdit),
);

class BotMessageSheet extends StatefulWidget {
  const BotMessageSheet({
    super.key,
    required this.text,
    required this.saved,
    required this.sample,
    this.canEdit = true,
  });

  final BotTextKey text;
  final String saved;
  final BotSample sample;
  final bool canEdit;

  @override
  State<BotMessageSheet> createState() => _BotMessageSheetState();
}

class _BotMessageSheetState extends State<BotMessageSheet> {
  late final _ctrl = TextEditingController(text: widget.saved);
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _insert(String name) {
    final sel = _ctrl.selection;
    final at = sel.isValid ? sel.start : _ctrl.text.length;
    final end = sel.isValid ? sel.end : _ctrl.text.length;
    final placeholder = '{$name}';
    _ctrl.value = TextEditingValue(
      text: _ctrl.text.replaceRange(at, end, placeholder),
      selection: TextSelection.collapsed(offset: at + placeholder.length),
    );
    setState(() => _error = null);
  }

  void _save() {
    final text = _ctrl.text.trim();
    final unknown = unknownPlaceholders(text, widget.text.placeholders);
    final error = text.isEmpty
        ? 'הטקסט לא יכול להישאר ריק'
        : unknown.isNotEmpty
        ? 'המשתנה {${unknown.first}} לא קיים בהודעה הזאת, והלקוח לא יראה אותו'
        : null;
    if (error != null) return setState(() => _error = error);
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeamSheetFrame(
      title: widget.text.label,
      subtitle: widget.text.when,
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          AppTextArea(
            label: 'הנוסח',
            controller: _ctrl,
            maxLength: 1000,
            minLines: 3,
            maxLines: 8,
            enabled: widget.canEdit,
            errorText: _error,
            onChanged: (_) => setState(() => _error = null),
          ),
          if (widget.canEdit) ...[
            Text('הוספה במקום הסמן', style: AppText.caption.copyWith(color: c.textSecondary)),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final p in widget.text.placeholders)
                  AppChip(label: botPlaceholderMeaning[p] ?? p, onSelected: (_) => _insert(p)),
              ],
            ),
          ],
          Text('כך הלקוח יראה', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
          BotPreviewPanel(
            children: [
              MessageBubble(
                text: widget.sample.fill(_ctrl.text),
                sender: MessageSender.bot,
                senderLabel: 'הבוט',
                time: '10:00',
              ),
            ],
          ),
        ],
      ),
      footer: widget.canEdit
          ? SheetActions(
              primaryLabel: 'שמירה',
              onPrimary: _save,
              secondaryLabel: 'ביטול',
              onSecondary: () => Navigator.of(context).pop(),
            )
          : SheetActions(primaryLabel: 'סגירה', onPrimary: () => Navigator.of(context).pop()),
    );
  }
}

/// A template, to read: Meta approved it once, and a new wording goes through Meta again.
Future<void> showBotTemplateSheet(
  BuildContext context, {
  required BotTemplate template,
  required WhatsAppTemplate? approved,
  required BotSample sample,
}) => showTeamSheet<void>(
  context,
  (sheetContext) => TeamSheetFrame(
    title: template.label,
    subtitle: template.when,
    onClose: () => Navigator.of(sheetContext).pop(),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.md,
      children: [
        if (approved == null)
          const AppBanner(
            message: 'התבנית עוד לא אושרה במטא. עד שתאושר, אחרי 24 שעות שקט הבוט לא יכול לשלוח אותה, והצוות מקבל התראה במקומה.',
            tone: FeedbackTone.warning,
          )
        else ...[
          const AppBanner(
            message: 'וואטסאפ מאפשר לכתוב ללקוח שלא ענה 24 שעות רק בתבנית שמטא אישרה. שינוי נוסח עובר אישור מחדש, ולכן אי אפשר לערוך אותה כאן.',
            tone: FeedbackTone.neutral,
          ),
          BotPreviewPanel(
            children: [
              MessageBubble(
                text: sample.fillTemplate(template, approved.bodyText),
                sender: MessageSender.bot,
                senderLabel: 'תבנית',
                time: '10:00',
              ),
            ],
          ),
        ],
      ],
    ),
    footer: SheetActions(primaryLabel: 'סגירה', onPrimary: () => Navigator.of(sheetContext).pop()),
  ),
);

/// The chat background the customer's view sits on, inside a settings panel.
class BotPreviewPanel extends StatelessWidget {
  const BotPreviewPanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.lg),
      decoration: BoxDecoration(
        color: c.bgCanvas,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.sm,
        children: children,
      ),
    );
  }
}
