import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/forms/submit_state.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/widgets/team_sheet.dart';
import '../data/settings_models.dart';
import '../state/settings_state.dart';

Future<void> showFaqSheet(
  BuildContext context, {
  FaqEntry? entry,
  bool canEdit = true,
}) => showTeamSheet<void>(
  context,
  (_) => FaqSheet(entry: entry, canEdit: canEdit),
);

/// A question and the answer the bot gives clients. Opens empty to add one; an artist sees an entry but cannot change it.
class FaqSheet extends ConsumerStatefulWidget {
  const FaqSheet({super.key, this.entry, this.canEdit = true});

  final FaqEntry? entry;
  final bool canEdit;

  @override
  ConsumerState<FaqSheet> createState() => _FaqSheetState();
}

class _FaqSheetState extends ConsumerState<FaqSheet> {
  late final _question = TextEditingController(
    text: widget.entry?.question ?? '',
  );
  late final _answer = TextEditingController(text: widget.entry?.answer ?? '');
  SubmitState _submit = const SubmitState();
  var _deleting = false;

  /// What the server takes for a question.
  static const _questionMax = 500;

  bool get _editing => widget.entry != null;

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final q = _question.text.trim();
    final a = _answer.text.trim();
    final checks = failedChecks({
      'question': q.isEmpty
          ? 'שאלה היא שדה חובה'
          : q.length > _questionMax
          ? 'השאלה ארוכה מדי. אפשר לכתוב עד $_questionMax תווים.'
          : null,
      'answer': a.isEmpty ? 'תשובה היא שדה חובה' : null,
    });
    if (checks.isNotEmpty)
      return setState(() => _submit = SubmitState(fieldErrors: checks));
    setState(() => _submit = const SubmitState(submitting: true));
    final section = ref.read(faqProvider.notifier);
    try {
      if (_editing) {
        await section.edit(widget.entry!.id, question: q, answer: a);
      } else {
        await section.add(question: q, answer: a);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(context, _editing ? 'השאלה עודכנה' : 'השאלה נוספה');
    } on AppError catch (e) {
      if (mounted) setState(() => _submit = stateAfterFailure(e));
    }
  }

  Future<void> _delete() async {
    final sure = await showAppDialog(
      context,
      title: 'מחיקת שאלה',
      body: 'הבוט יפסיק להשתמש בתשובה הזאת. אי אפשר לשחזר אותה.',
      confirmLabel: 'מחיקה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !mounted) return;
    setState(() {
      _submit = const SubmitState(submitting: true);
      _deleting = true;
    });
    try {
      await ref.read(faqProvider.notifier).remove(widget.entry!.id);
      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(context, 'השאלה נמחקה');
    } on AppError catch (e) {
      if (mounted) {
        setState(() {
          _submit = stateAfterFailure(e);
          _deleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _submit.submitting;
    final enabled = widget.canEdit && !busy;
    final desk = context.onDesk;
    final entry = widget.entry;
    if (desk && !widget.canEdit && entry != null) {
      // Nothing to fill: the question and its answer, as they are.
      return TeamSheetFrame(
        title: entry.question,
        onClose: () => Navigator.of(context).pop(),
        body: SizedBox(
          width: double.infinity,
          child: Text(
            entry.pin == null ? entry.answer : '${entry.answer}\n\nעם התשובה נשלחת גם סיכת מיקום בוואטסאפ: ${entry.pin}',
            style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary),
          ),
        ),
        footer: SheetActions(primaryLabel: 'סגירה', onPrimary: () => Navigator.of(context).pop()),
      );
    }
    final saving = busy && !_deleting;
    return TeamSheetFrame(
      title: !widget.canEdit
          ? 'שאלה נפוצה'
          : (_editing ? 'עריכת שאלה' : 'שאלה חדשה'),
      subtitle: widget.canEdit ? null : 'רק בעלים ומנהלים יכולים לשנות שאלות.',
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (_submit.error != null)
            AppBanner(
              message: _submit.error!.message,
              tone: FeedbackTone.danger,
            ),
          AppTextField(
            label: 'השאלה',
            hint: 'לדוגמה: כמה כואב קעקוע?',
            controller: _question,
            enabled: enabled,
            errorText: _submit.fieldErrors['question'],
            textInputAction: TextInputAction.next,
          ),
          AppTextArea(
            label: 'התשובה',
            hint: 'מה הבוט עונה ללקוח',
            controller: _answer,
            maxLength: 5000,
            minLines: 4,
            maxLines: 10,
            enabled: enabled,
            errorText: _submit.fieldErrors['answer'],
          ),
          if (entry?.pin case final pin?) Text('עם התשובה נשלחת גם סיכת מיקום בוואטסאפ: $pin', style: context.under.copyWith(color: context.colors.textSecondary)),
          if (_editing && widget.canEdit && !desk)
            AppButton(
              label: 'מחיקת השאלה',
              style: AppButtonStyle.danger,
              size: AppButtonSize.small,
              icon: AppIcons.trash,
              expand: true,
              onPressed: busy ? null : _delete,
            ),
        ],
      ),
      footer: desk
          ? Row(
              children: [
                AppButton(label: saving ? 'שומרים…' : (_editing ? 'שמירה' : 'הוספה'), loading: saving, onPressed: busy ? null : _save),
                const SizedBox(width: Space.sm),
                AppButton(label: 'ביטול', style: AppButtonStyle.tertiary, onPressed: busy ? null : () => Navigator.of(context).pop()),
                // Deleting stands as far from saving as the dialog allows.
                if (_editing) ...[
                  const Spacer(),
                  AppButton(
                    label: _deleting ? 'מוחקים…' : 'מחיקת השאלה',
                    icon: _deleting ? null : AppIcons.trash,
                    style: AppButtonStyle.dangerSubtle,
                    loading: _deleting,
                    onPressed: busy ? null : _delete,
                  ),
                ],
              ],
            )
          : widget.canEdit
          ? SheetActions(
              primaryLabel: busy ? 'שומרים…' : (_editing ? 'שמירה' : 'הוספה'),
              onPrimary: busy ? null : _save,
              secondaryLabel: 'ביטול',
              onSecondary: busy ? null : () => Navigator.of(context).pop(),
            )
          : SheetActions(
              primaryLabel: 'סגירה',
              onPrimary: () => Navigator.of(context).pop(),
            ),
    );
  }
}
