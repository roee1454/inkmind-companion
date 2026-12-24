import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart';
import '../state/decisions_state.dart';
import 'decision_mark.dart';

/// The way into the decisions, at the top of the inbox: how many wait, how long the oldest has waited and which kinds.
/// It scrolls with the conversations and is gone when nothing waits.
class DecisionsStrip extends ConsumerWidget {
  const DecisionsStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(decisionsProvider);
    if (all.isEmpty) return const SizedBox.shrink();
    final now = DateTime.now();
    final oldest = all.map((d) => d.since).reduce((a, b) => a.isBefore(b) ? a : b);
    final kinds = <DecisionType>{for (final d in all) d.type}.take(3);
    return Padding(
      padding: context.onCard ? const EdgeInsets.fromLTRB(Space.md, Space.xs, Space.md, Space.sm) : const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.xs),
      child: AttentionStrip(
        title: all.length == 1 ? 'החלטה אחת מחכה לך' : '${all.length} החלטות מחכות לך',
        subtitle: all.length == 1 ? 'מחכה ${_ago(oldest, now)}' : 'הוותיקה מחכה ${_ago(oldest, now)}',
        icon: AppIcons.decisions,
        marks: [for (final k in kinds) (decisionIcon(k), decisionTone(k))],
        onTap: () => context.push(Paths.decisions),
      ),
    );
  }
}

/// "מחכה מלפני 3 שעות", and "מחכה מהרגע" for a new one.
String _ago(DateTime since, DateTime now) {
  final s = botCardSince(since, now);
  return s == 'הרגע' ? 'מהרגע' : 'מ$s';
}
