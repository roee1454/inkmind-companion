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
import '../widgets/decision_pane.dart';
import '../widgets/decision_row.dart';

/// "החלטות": everything that waits for a person, one row each (a handover, a parked question, a draft, and the bot
/// engine's cards), by type. Opened from the strip at the top of the inbox, with a way back to it. A decided card leaves the
/// list and the customer is told.
///
/// A phone has a page of rows with their buttons, over the tab bar. A computer has the list beside the open decision
/// ([DecisionPane]), which is answered in place; then the next one opens.
class DecisionsScreen extends ConsumerWidget {
  const DecisionsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) => Future.wait([
    ref.read(botCardsProvider.notifier).refresh(),
    ref.read(chatListProvider.notifier).refresh(),
    ref.read(parkedQuestionsProvider.notifier).refresh(),
  ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (AppMotion.isWide(context)) return const _DecisionsDesk();
    final all = ref.watch(decisionsProvider);
    return Scaffold(
      backgroundColor: context.ground,
      body: Column(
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

    if (all.isEmpty && context.onPhone) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [SliverFillRemaining(hasScrollBody: false, child: Center(child: _Empty(nothing: true, type: type)))],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        // The chips scroll away with the list (product principle 3).
        if (all.isNotEmpty) _TypeChips(all: all, selected: type),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Space.xxl),
            child: _Empty(nothing: all.isEmpty, type: type),
          )
        else
          for (final d in visible) DecisionRow(key: ValueKey(d.id), decision: d, now: now, notify: notify),
      ],
    );
  }
}

Map<DecisionType, int> _countsOf(List<Decision> all) {
  final counts = <DecisionType, int>{};
  for (final d in all) {
    counts[d.type] = (counts[d.type] ?? 0) + 1;
  }
  return counts;
}

/// Nothing waits at all ([nothing]), or nothing of the picked type.
class _Empty extends ConsumerWidget {
  const _Empty({required this.nothing, required this.type});

  final bool nothing;
  final DecisionType? type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void all() => ref.read(decisionTypeFilterProvider.notifier).set(null);
    if (nothing) {
      return const AppEmptyState(
        icon: AppIcons.check,
        title: 'אין החלטות פתוחות',
        description: 'הבוט מטפל בלקוחות. כשהוא יצטרך אותך, ההחלטה תופיע כאן ובראש השיחות.',
      );
    }
    return type == DecisionType.question
        ? AppEmptyState(
            icon: AppIcons.helpCircle,
            title: 'אין שאלות שמחכות',
            description: 'כשהבוט לא יודע לענות על שאלה של לקוח, היא תופיע כאן.',
            actionLabel: 'הצגת הכל',
            onAction: all,
          )
        : AppEmptyState(icon: AppIcons.filter, title: 'אין החלטות מהסוג הזה', description: 'כל השאר עדיין מחכות.', actionLabel: 'הצגת הכל', onAction: all);
  }
}

/// "הכל" and a chip for each type that has something waiting, with its count.
class _TypeChips extends ConsumerWidget {
  const _TypeChips({required this.all, required this.selected});

  final List<Decision> all;
  final DecisionType? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = _countsOf(all);
    final set = ref.read(decisionTypeFilterProvider.notifier).set;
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

/// The page of a computer: the list on one card and the open decision on the other. With nothing to open there is one card.
class _DecisionsDesk extends ConsumerStatefulWidget {
  const _DecisionsDesk();

  @override
  ConsumerState<_DecisionsDesk> createState() => _DecisionsDeskState();
}

class _DecisionsDeskState extends ConsumerState<_DecisionsDesk> {
  void _notify(String message, FeedbackTone tone) {
    if (mounted) AppToast.show(context, message, tone: tone);
  }

  /// Loads again what failed; the rest keeps what it shows.
  void _retry() {
    if (ref.read(botCardsProvider).hasError) ref.invalidate(botCardsProvider);
    if (ref.read(chatListProvider).hasError) ref.read(chatListProvider.notifier).retry();
    if (ref.read(parkedQuestionsProvider).hasError) ref.invalidate(parkedQuestionsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(botCardsProvider);
    final all = ref.watch(decisionsProvider);
    final visible = ref.watch(visibleDecisionsProvider);
    final type = ref.watch(decisionTypeFilterProvider);
    final partial = ref.watch(decisionsPartialProvider);
    final open = ref.read(openDecisionProvider);
    final counts = _countsOf(all);

    final types = AppDropdown<DecisionType>(
      noneLabel: all.isEmpty ? 'הכל' : 'הכל ${all.length}',
      value: type,
      options: [
        for (final t in DecisionType.values)
          if ((counts[t] ?? 0) > 0 || t == type) ('${t.chip} ${counts[t] ?? 0}', t),
      ],
      onChanged: ref.read(decisionTypeFilterProvider.notifier).set,
    );
    final failed = cards.hasError && !cards.hasValue;
    final missing = partial && !failed;
    Widget head({Widget? filter}) => AppTopBar(
      onBack: () => goBack(context, fallback: Paths.chats),
      tabs: const [AppTabData('החלטות')],
      index: 0,
      onChanged: (_) {},
      below: filter == null && !missing
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: [
                ?filter,
                if (missing) AppBanner(message: 'חלק מההחלטות לא נטענו.', tone: FeedbackTone.warning, quiet: true, actionLabel: 'ניסיון חוזר', onAction: _retry),
              ],
            ),
    );
    Widget page(Widget child) => Scaffold(backgroundColor: context.ground, body: DeskPage(child: child));
    Widget single(Widget body, {Widget? filter}) => page(
      AppCard.pane(
        child: Column(
          children: [
            head(filter: filter == null ? null : Align(alignment: AlignmentDirectional.centerStart, child: SizedBox(width: 280, child: filter))),
            Expanded(child: Center(child: SingleChildScrollView(primary: false, child: body))),
          ],
        ),
      ),
    );
    Widget pair(Widget rows, Widget detail) => page(
      DeskPair(
        roomy: true,
        list: Column(children: [head(filter: types), Expanded(child: rows)]),
        // With a mouse, what the customer wrote can be selected and copied.
        detail: SelectionArea(child: detail),
      ),
    );

    if (failed) {
      return single(SectionView(value: cards, onRetry: _retry, errorTitle: 'לא הצלחנו לטעון את ההחלטות', builder: (_, _) => const SizedBox.shrink()));
    }
    if (!ref.watch(decisionsSettledProvider)) {
      return pair(
        ListView(physics: const NeverScrollableScrollPhysics(), children: [for (var i = 0; i < 10; i++) const ListRowSkeleton()]),
        const DecisionPaneSkeleton(),
      );
    }
    if (visible.isEmpty) {
      final nothing = all.isEmpty;
      // Nothing is known to wait, but not everything answered: that is not "nothing waits".
      return single(nothing && partial ? const SizedBox.shrink() : _Empty(nothing: nothing, type: type), filter: nothing ? null : types);
    }
    final now = DateTime.now();
    final shown = open.among(visible, type);
    return pair(
      PagedList(
        count: visible.length,
        extent: 61,
        keyOf: (i) => visible[i].id,
        resetKey: type,
        reveal: shown.id,
        itemBuilder: (_, i) => DecisionLine(
          decision: visible[i],
          now: now,
          selected: visible[i].id == shown.id,
          onTap: () => setState(() => open.open(visible[i])),
        ),
      ),
      DecisionPane(key: ValueKey(shown.id), decision: shown, notify: _notify),
    );
  }
}
