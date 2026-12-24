import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/analytics_text.dart';

/// One question and its answer in a line: the question, the answer in a few words, and the figure behind it.
///
/// This is the phone's row: a tap opens [details] in place, under it. On a computer it is [DeskAnswerRow].
class AnswerRow extends StatelessWidget {
  const AnswerRow({
    super.key,
    required this.question,
    required this.answer,
    required this.onTap,
    required this.details,
    this.open = false,
    this.showDivider = true,
  });

  final Question question;
  final Answer answer;
  final VoidCallback onTap;
  final bool open;

  /// What opens under the row.
  final Widget details;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: open,
          child: AppListRow(
            title: questionTitle(question),
            subtitle: answer.text,
            subtitleMaxLines: 2,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.sm,
              children: [
                if (answer.figure != null) _Figure(answer: answer),
                AppGlyphIcon(open ? AppIcons.chevronUp : AppIcons.chevronDown, size: 20, color: c.iconSecondary),
              ],
            ),
            showDivider: false,
            onTap: onTap,
          ),
        ),
        AnimatedSize(
          duration: AppMotion.tab,
          curve: AppMotion.curve,
          alignment: AlignmentDirectional.topCenter,
          child: open
              ? Padding(
                  padding: EdgeInsets.fromLTRB(context.groupInset, Space.xs, context.groupInset, Space.lg),
                  child: SizedBox(width: double.infinity, child: details),
                )
              : const SizedBox(width: double.infinity),
        ),
        if (showDivider) Container(height: 1, color: c.borderDefault),
      ],
    );
  }
}

/// The figure and the word under it. Quiet when the answer names no winner.
class _Figure extends StatelessWidget {
  const _Figure({required this.answer});

  final Answer answer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: Space.xxs,
      children: [
        Text(answer.figure!, style: AppText.numberLarge.copyWith(color: answer.concluded ? c.textPrimary : c.textSecondary)),
        if (answer.caption != null) Text(answer.caption!, style: context.meta.copyWith(color: c.textSecondary)),
      ],
    );
  }
}

/// The same question in the list of a computer: a click picks it, and its details stand on the card beside the list.
class DeskAnswerRow extends StatelessWidget {
  const DeskAnswerRow({super.key, required this.question, required this.answer, required this.onTap, this.selected = false, this.showDivider = true});

  final Question question;

  /// Null while the report loads.
  final Answer? answer;
  final VoidCallback onTap;
  final bool selected;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final quiet = selected ? c.textPrimary : c.textSecondary;
    final a = answer;
    return Semantics(
      selected: selected,
      child: DeskListRow(
        selected: selected,
        showDivider: showDivider,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(questionTitle(question), style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.375)),
                    if (a == null)
                      const Padding(padding: EdgeInsets.only(top: 6, bottom: 2), child: AppSkeleton(width: 150, height: 12))
                    else
                      Text(a.text, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: quiet)),
                  ],
                ),
              ),
              const SizedBox(width: Space.lg),
              if (a == null)
                const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: Space.xs,
                  children: [AppSkeleton(width: 28, height: 18), AppSkeleton(width: 52, height: 10)],
                )
              else if (a.figure != null)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(a.figure!, style: AppText.titleSmall.copyWith(color: a.concluded || selected ? c.textPrimary : c.textSecondary)),
                    if (a.caption != null) Text(a.caption!, style: AppText.caption.copyWith(color: quiet)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
