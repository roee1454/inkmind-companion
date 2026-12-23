import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/analytics_text.dart';

/// One question and its answer in a line: the question, the answer in a few words, and the figure behind it.
///
/// On a phone a tap opens [details] in place, under the row. On a computer the row only picks the question, whose
/// details stand beside the list ([details] is null and [selected] marks the row).
class AnswerRow extends StatelessWidget {
  const AnswerRow({
    super.key,
    required this.question,
    required this.answer,
    required this.onTap,
    this.open = false,
    this.selected = false,
    this.details,
    this.showDivider = true,
  });

  final Question question;
  final Answer answer;
  final VoidCallback onTap;
  final bool open;
  final bool selected;

  /// What opens under the row; null where the details stand elsewhere.
  final Widget? details;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inPlace = details != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: inPlace ? open : null,
          selected: inPlace ? null : selected,
          child: AppListRow(
            title: questionTitle(question),
            subtitle: answer.text,
            subtitleMaxLines: 2,
            selected: selected,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.sm,
              children: [
                if (answer.figure != null) _Figure(answer: answer),
                AppGlyphIcon(
                  inPlace ? (open ? AppIcons.chevronUp : AppIcons.chevronDown) : AppIcons.forward,
                  size: 20,
                  color: c.iconSecondary,
                ),
              ],
            ),
            showDivider: false,
            onTap: onTap,
          ),
        ),
        if (inPlace)
          AnimatedSize(
            duration: AppMotion.tab,
            curve: AppMotion.curve,
            alignment: AlignmentDirectional.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.lg),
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
        if (answer.caption != null) Text(answer.caption!, style: AppText.caption.copyWith(color: c.textSecondary)),
      ],
    );
  }
}
