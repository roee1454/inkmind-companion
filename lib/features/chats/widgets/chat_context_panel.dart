import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/data/customer_models.dart';
import '../../customers/state/customers_state.dart';
import '../../customers/widgets/customer_widgets.dart';
import '../../bot_cards/logic/bot_card_format.dart' show botCardSince;
import '../../parked_questions/modals/answer_sheet.dart';
import '../../parked_questions/state/parked_questions_state.dart';
import '../state/thread_state.dart';

/// Beside a conversation on a large computer screen: the questions that wait for an answer, the customer's projects
/// (stage, sessions, next appointment) and money, so staff answer with the whole picture without leaving the chat.
class ChatContextPanel extends ConsumerWidget {
  const ChatContextPanel({super.key, required this.chatId});

  final String chatId;

  static const width = 340.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final customerId = ref.watch(threadProvider(chatId).select((t) => t.value?.chat.customerId));
    return Container(
      width: width,
      color: c.bgSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // As tall as the conversation's header beside it, so the two read as one bar.
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            alignment: AlignmentDirectional.centerStart,
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderDefault))),
            child: Text('פרויקטים וכסף', style: AppText.titleSmall.copyWith(color: c.textPrimary)),
          ),
          Expanded(child: customerId == null ? const SizedBox.shrink() : _Content(chatId: chatId, customerId: customerId)),
        ],
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.chatId, required this.customerId});

  final String chatId;
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final overview = ref.watch(customerOverviewProvider(customerId));
    Widget note(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Text(text, style: AppText.bodySmall.copyWith(color: c.textTertiary)),
    );
    final questions = ref.watch(openQuestionsOfProvider(chatId));
    // The conversation is open beside this panel, so its thread is alive.
    final thread = ref.read(threadProvider(chatId).notifier);
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        if (questions.isNotEmpty) ...[
          Text('שאלות פתוחות', style: AppText.labelLarge.copyWith(color: c.textSecondary)),
          const SizedBox(height: Space.sm),
          for (final q in questions)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: PendingActionBar(
                icon: AppIcons.helpCircle,
                tone: q.urgent ? MarkTone.warning : MarkTone.info,
                title: q.question,
                subtitle: botCardSince(q.createdAt, now),
                actionLabel: 'לענות',
                onAction: () => answerParkedQuestion(context, ref, q, onSent: thread.received),
                onOpen: () => showParkedQuestionActions(context, ref, q, inThread: true, onSent: thread.received),
              ),
            ),
          const SizedBox(height: Space.lg),
        ],
        Text('פרויקטים', style: AppText.labelLarge.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.xs),
        overview.when(
          loading: () => const Padding(padding: EdgeInsets.all(Space.lg), child: Center(child: AppSpinner(size: SpinnerSize.small))),
          error: (_, _) => note('לא הצלחנו לטעון את הפרויקטים.'),
          data: (o) => o.projects.isEmpty
              ? note('אין פרויקטים עדיין.')
              : Column(children: [for (final p in _ordered(o.projects)) _ProjectTile(project: p)]),
        ),
        const SizedBox(height: Space.xl),
        Text('כסף', style: AppText.labelLarge.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.sm),
        overview.maybeWhen(data: (o) => MoneySummary(totals: o.totals), orElse: () => const SizedBox.shrink()),
        const SizedBox(height: Space.xl),
        AppButton(
          label: 'כרטיס לקוח',
          icon: AppIcons.user,
          style: AppButtonStyle.secondary,
          expand: true,
          onPressed: () => AppLinks.customer(context, customerId),
        ),
      ],
    );
  }

  /// Open work first (a project with a next appointment, then the rest), finished and lost ones last.
  static List<CustomerProject> _ordered(List<CustomerProject> projects) {
    int rank(CustomerProject p) => switch (p.stage) {
      'completed' || 'lost' => 2,
      _ => p.nextAppointmentAt != null ? 0 : 1,
    };
    return [...projects]..sort((a, b) => rank(a).compareTo(rank(b)));
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({required this.project});

  final CustomerProject project;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () => AppLinks.project(context, project.id),
    borderRadius: Radii.sm,
    motion: PressMotion.none,
    semanticLabel: project.title,
    builder: (_, _) => CustomerProjectRow(project: project),
  );
}
