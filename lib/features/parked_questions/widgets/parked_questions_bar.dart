import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/parked_question_models.dart';
import '../logic/parked_format.dart';
import '../modals/answer_sheet.dart';
import '../state/parked_questions_state.dart';

/// The questions of one conversation that wait for staff, as one strip above the composer: what was asked, how long
/// ago, and "לענות". While the bot is on duty there is no composer, so this is how staff answer without taking the
/// conversation from it. The arrow (or a tap on the strip) offers the other ways to close it. With more than one, a
/// swipe or the dots move between them; the count shows only then.
class ParkedQuestionsBar extends ConsumerStatefulWidget {
  const ParkedQuestionsBar({super.key, required this.conversationId, this.onSent});

  final String conversationId;

  /// The conversation's own thread, to show a sent answer at once.
  final AnswerSent? onSent;

  @override
  ConsumerState<ParkedQuestionsBar> createState() => _ParkedQuestionsBarState();
}

class _ParkedQuestionsBarState extends ConsumerState<ParkedQuestionsBar> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final questions = ref.watch(openQuestionsOfProvider(widget.conversationId));
    if (questions.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    final i = _index.clamp(0, questions.length - 1);
    final q = questions[i];
    void go(int to) => setState(() => _index = (to + questions.length) % questions.length);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: context.onPhone ? null : Border(top: BorderSide(color: c.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.sm,
          children: [
            if (questions.length > 1)
              Row(
                children: [
                  Expanded(
                    child: Text('${questions.length} שאלות מחכות', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
                  ),
                  PagerDots(count: questions.length, index: i, onSelect: go),
                ],
              ),
            GestureDetector(
              onHorizontalDragEnd: questions.length < 2
                  ? null
                  : (e) {
                      final v = e.primaryVelocity ?? 0;
                      if (v.abs() < 200) return;
                      final rtl = Directionality.of(context) == TextDirection.rtl;
                      go(i + ((v > 0) == rtl ? 1 : -1));
                    },
              child: AnimatedSwitcher(
                duration: AppMotion.tab,
                child: PendingActionBar(
                  key: ValueKey(q.id),
                  icon: AppIcons.helpCircle,
                  tone: q.urgent ? MarkTone.warning : MarkTone.info,
                  title: 'שאלה מחכה לתשובה',
                  subtitle: questionSubtitle(q, DateTime.now()),
                  actionLabel: 'לענות',
                  onAction: () => answerParkedQuestion(context, ref, q, onSent: widget.onSent),
                  onOpen: () => showParkedQuestionActions(context, ref, q, inThread: true, onSent: widget.onSent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The question a staff message answered, by id, among a conversation's questions.
ParkedQuestion? questionById(List<ParkedQuestion> all, String? id) => id == null ? null : all.where((q) => q.id == id).firstOrNull;
