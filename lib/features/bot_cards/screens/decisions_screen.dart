import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/state/chats_state.dart';
import '../../parked_questions/state/parked_questions_state.dart';
import '../../settings/widgets/settings_frame.dart' show SectionView;
import '../logic/decisions.dart';
import '../state/bot_cards_state.dart';
import '../state/decisions_state.dart';
import '../widgets/decision_row.dart';

/// "החלטות": everything that waits for a person, one row each (a handover, a parked question, a draft, and the bot
/// engine's cards), with a chip per type. Opened from the strip at the top of the inbox; a page of its own, over the tab
/// bar, with a back button. A decided card leaves the list and the customer is told.
class DecisionsScreen extends ConsumerWidget {
  const DecisionsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) => Future.wait([
    ref.read(botCardsProvider.notifier).refresh(),
    ref.read(chatListProvider.notifier).refresh(),
    ref.read(parkedQuestionsProvider.notifier).refresh(),
  ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(decisionsProvider);
    return Scaffold(
      backgroundColor: context.ground,
      body: DeskPage(
        child: Column(
        children: [
          AppTopBar(
            onBack: () => goBack(context, fallback: Paths.chats),
            tabs: [AppTabData('החלטות', count: all.isEmpty ? null : all.length)],
            index: 0,
            onChanged: (_) {},
          ),
          Expanded(
            child: UnderTopBar(
              child: SectionView<List<Object?>>(
                value: ref.watch(botCardsProvider),
                onRetry: () => ref.invalidate(botCardsProvider),
                errorTitle: 'לא הצלחנו לטעון את ההחלטות',
                skeleton: ListView(
                  physics: const NeverScrollableScrollPhysics(),
                  children: [for (var i = 0; i < 5; i++) const ListRowSkeleton()],
                ),
                builder: (context, _) => AppRefresh(onRefresh: () => _refresh(ref), child: const _List()),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _List extends ConsumerWidget {
  const _List();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(decisionsProvider);
    final visible = ref.watch(visibleDecisionsProvider);
    final type = ref.watch(decisionTypeFilterProvider);
    final now = DateTime.now();
    void notify(String m, FeedbackTone tone) => AppToast.show(context, m, tone: tone);

    final Widget empty = all.isEmpty
        ? const AppEmptyState(
            icon: AppIcons.check,
            title: 'אין החלטות פתוחות',
            description: 'הבוט מטפל בלקוחות. כשהוא יצטרך אותך, ההחלטה תופיע כאן ובראש השיחות.',
          )
        : type == DecisionType.question
        ? AppEmptyState(
            icon: AppIcons.helpCircle,
            title: 'אין שאלות שמחכות',
            description: 'כשהבוט לא יודע לענות על שאלה של לקוח, היא תופיע כאן.',
            actionLabel: 'הצגת הכל',
            onAction: () => ref.read(decisionTypeFilterProvider.notifier).set(null),
          )
        : AppEmptyState(
            icon: AppIcons.filter,
            title: 'אין החלטות מהסוג הזה',
            description: 'כל השאר עדיין מחכות.',
            actionLabel: 'הצגת הכל',
            onAction: () => ref.read(decisionTypeFilterProvider.notifier).set(null),
          );

    // On a computer the rows are cut into pages that fit the window, under the type's dropdown.
    if (AppMotion.isWide(context) && visible.isNotEmpty) {
      return PagedList(
        count: visible.length,
        extent: 96,
        keyOf: (i) => visible[i].id,
        resetKey: type,
        header: _TypeChips(all: all, selected: type),
        itemBuilder: (_, i) => DecisionRow(decision: visible[i], now: now, notify: notify),
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        // The chips scroll away with the list (product principle 3).
        if (all.isNotEmpty) _TypeChips(all: all, selected: type),
        if (visible.isEmpty)
          Padding(padding: const EdgeInsets.only(top: Space.xxl), child: empty)
        else
          for (final d in visible) DecisionRow(key: ValueKey(d.id), decision: d, now: now, notify: notify),
      ],
    );
  }
}

/// "הכל" and a chip for each type that has something waiting, with its count.
class _TypeChips extends ConsumerWidget {
  const _TypeChips({required this.all, required this.selected});

  final List<Decision> all;
  final DecisionType? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = <DecisionType, int>{};
    for (final d in all) {
      counts[d.type] = (counts[d.type] ?? 0) + 1;
    }
    final set = ref.read(decisionTypeFilterProvider.notifier).set;
    // On a computer the types are one dropdown, not a row of chips.
    if (AppMotion.isWide(context)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.xs),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: 280,
            child: AppDropdown<DecisionType>(
              noneLabel: 'הכל ${all.length}',
              value: selected,
              options: [
                for (final t in DecisionType.values)
                  if ((counts[t] ?? 0) > 0 || t == selected) ('${t.chip} ${counts[t] ?? 0}', t),
              ],
              onChanged: set,
            ),
          ),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.xs),
      child: Row(
        spacing: Space.sm,
        children: [
          AppChip(label: 'הכל ${all.length}', selected: selected == null, onSelected: (_) => set(null)),
          for (final t in DecisionType.values)
            if ((counts[t] ?? 0) > 0 || t == selected)
              AppChip(label: '${t.chip} ${counts[t] ?? 0}', selected: t == selected, onSelected: (_) => set(t == selected ? null : t)),
        ],
      ),
    );
  }
}
